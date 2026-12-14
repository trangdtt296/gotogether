package vn.gotogether.seasons.service;

import java.time.Clock;
import java.time.Instant;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.Objects;
import java.util.Set;
import java.util.stream.Collectors;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.cities.api.CityApi;
import vn.gotogether.cities.api.CityApi.CitySummary;
import vn.gotogether.leaderboard.api.LeaderboardSnapshotApi;
import vn.gotogether.seasons.domain.Season;
import vn.gotogether.seasons.domain.SeasonStatus;
import vn.gotogether.seasons.dto.request.SaveSeasonRequest;
import vn.gotogether.seasons.dto.response.AdminSeasonResponse;
import vn.gotogether.seasons.dto.response.SeasonDefaultsResponse;
import vn.gotogether.seasons.repository.SeasonRepository;
import vn.gotogether.seasons.repository.SeasonWeekRepository;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.shared.audit.AdminAuditLogger;
import vn.gotogether.shared.error.ApiException;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.ErrorCode;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.shared.error.NotFoundException;

/** ADM-19 Mùa chơi: danh sách, tạo (Nháp), công bố, sửa / xóa, chốt bảng xếp hạng, mở poster. */
@Service
@RequiredArgsConstructor
@Transactional
public class SeasonAdminService {

  static final String TARGET_TYPE = "SEASON";

  private static final DateTimeFormatter DATE = DateTimeFormatter.ofPattern("dd/MM/yyyy");

  private final SeasonRepository seasons;
  private final SeasonWeekRepository weeks;
  private final CityApi cities;
  private final LeaderboardSnapshotApi leaderboard;
  private final AdminAuditLogger audit;
  private final SystemParameterApi params;
  private final Clock clock;

  /** Người thao tác, ghi vào nhật ký quản trị (ADM-25). */
  public record Actor(String accountId, String role, String ipAddress) {}

  @Transactional(readOnly = true)
  public List<AdminSeasonResponse> list() {
    Set<Long> active = cities.list().stream().map(CitySummary::id).collect(Collectors.toSet());
    // Thành phố đã xóa thì mùa của nó không còn hiện
    return seasons.findByDeletedFalseOrderByStartDateDesc().stream()
        .filter(s -> active.contains(s.getCityId()))
        .map(this::toResponse)
        .toList();
  }

  /** Số tuần điền sẵn lấy từ tham số hệ thống (ADM-22). */
  @Transactional(readOnly = true)
  public SeasonDefaultsResponse defaults() {
    return new SeasonDefaultsResponse(
        params.getInt(ParamKey.SEASON_DEFAULT_WEEKS), Season.MIN_WEEKS, Season.MAX_WEEKS);
  }

  /** AC-01. BR-01: ngày kết thúc tự tính (AT-01). */
  public AdminSeasonResponse create(SaveSeasonRequest body, Actor actor) {
    weeks.lockCalendar();
    if (!cities.exists(body.cityId())) {
      throw new ApiException(ErrorCode.BAD_REQUEST, "Thành phố không tồn tại");
    }
    checkDates(body.cityId(), body.startDate(), body.weeks(), null);
    Season season = new Season();
    season.setCityId(body.cityId());
    season.setName(normalize(body.name()));
    season.setStartDate(body.startDate());
    season.setEndDate(Season.endDateOf(body.startDate(), body.weeks()));
    // Người tạo chọn Nháp hoặc công bố ngay
    boolean publish = Boolean.TRUE.equals(body.publish());
    Instant now = Instant.now(clock);
    if (publish) {
      requireNotEnded(season, now);
    }
    season.setPublishedAt(publish ? now : null);
    seasons.saveAndFlush(season);
    weeks.createWeeks(season, clock.getZone());
    log(actor, "SEASON_CREATE", season, null, describe(season));
    if (publish) {
      log(actor, "SEASON_PUBLISH", season, null, describe(season));
    }
    return toResponse(season);
  }

  /** Nháp → Sắp diễn ra / Đang chạy. Công bố rồi thì không quay lại Nháp. */
  public AdminSeasonResponse publish(long id, Actor actor) {
    weeks.lockCalendar();
    Season season = find(id);
    Instant now = Instant.now(clock);
    if (season.statusAt(now, clock.getZone()) != SeasonStatus.DRAFT) {
      throw new ApiException(ErrorCode.CONFLICT, "Chỉ công bố được mùa đang là Nháp.");
    }
    requireNotEnded(season, now);
    season.setPublishedAt(now);
    seasons.saveAndFlush(season);
    log(actor, "SEASON_PUBLISH", season, null, describe(season));
    return toResponse(season);
  }

  private void requireNotEnded(Season season, Instant now) {
    if (!now.isBefore(season.endsAt(clock.getZone()))) {
      throw new ApiException(
          ErrorCode.CONFLICT, "Mùa đã qua ngày kết thúc. Đổi ngày bắt đầu rồi công bố.");
    }
  }

  /**
   * Hủy mùa Sắp diễn ra, không khôi phục được. Lịch đã xếp (chưa phát hành) bị bỏ nên nhiệm vụ dùng
   * lại được; khoảng thời gian của mùa trống lại.
   */
  public AdminSeasonResponse cancel(long id, Actor actor) {
    weeks.lockCalendar();
    Season season = find(id);
    Instant now = Instant.now(clock);
    if (season.statusAt(now, clock.getZone()) != SeasonStatus.UPCOMING) {
      throw new ApiException(ErrorCode.CONFLICT, "Chỉ hủy được mùa Sắp diễn ra.");
    }
    int schedules = weeks.deleteWeeksAfter(id, 0);
    season.setCancelledAt(now);
    seasons.saveAndFlush(season);
    String removed = schedules > 0 ? "Bỏ " + schedules + " lịch nhiệm vụ" : null;
    log(actor, "SEASON_CANCEL", season, describe(season), removed);
    return toResponse(season);
  }

  /** Mùa Nháp sửa được mọi thứ; lịch đã xếp đi theo số tuần, tuần bị bớt thì bỏ lịch của nó. */
  private AdminSeasonResponse updateDraft(Season season, SaveSeasonRequest body, Actor actor) {
    checkDates(season.getCityId(), body.startDate(), body.weeks(), season.getId());
    String before = describe(season);
    int schedules = weeks.deleteWeeksAfter(season.getId(), body.weeks());
    season.setName(normalize(body.name()));
    season.setStartDate(body.startDate());
    season.setEndDate(Season.endDateOf(body.startDate(), body.weeks()));
    // Nút "Lưu và công bố": lưu và công bố trong cùng một lần
    boolean publish = Boolean.TRUE.equals(body.publish());
    if (publish) {
      Instant now = Instant.now(clock);
      requireNotEnded(season, now);
      season.setPublishedAt(now);
    }
    seasons.saveAndFlush(season);
    weeks.createWeeks(season, clock.getZone());
    String after = describe(season);
    if (!before.equals(after)) {
      String removed = schedules > 0 ? ", bỏ " + schedules + " lịch nhiệm vụ" : "";
      log(actor, "SEASON_UPDATE", season, before, after + removed);
    }
    if (publish) {
      log(actor, "SEASON_PUBLISH", season, null, after);
    }
    return toResponse(season);
  }

  /** AC-04: sửa mùa Sắp diễn ra; mùa Đang chạy chỉ đổi tên hoặc kết thúc sớm hơn (QĐ-74). */
  public AdminSeasonResponse update(long id, SaveSeasonRequest body, Actor actor) {
    weeks.lockCalendar();
    Season season = find(id);
    if (!season.getCityId().equals(body.cityId())) {
      throw new ApiException(ErrorCode.CONFLICT, "Không đổi được thành phố của mùa.");
    }
    SeasonStatus status = season.statusAt(Instant.now(clock), clock.getZone());
    if (status == SeasonStatus.DRAFT) {
      return updateDraft(season, body, actor);
    }
    if (status == SeasonStatus.RUNNING) {
      return updateRunning(season, body, actor);
    }
    requireUpcoming(season);
    String before = describe(season);
    boolean moved =
        !Objects.equals(season.getStartDate(), body.startDate()) || season.weeks() != body.weeks();
    if (moved) {
      requireNoSchedule(id);
      checkDates(season.getCityId(), body.startDate(), body.weeks(), id);
      // Xóa tuần cũ trước khi đổi số tuần
      weeks.deleteWeeks(id);
      season.setStartDate(body.startDate());
      season.setEndDate(Season.endDateOf(body.startDate(), body.weeks()));
    }
    season.setName(normalize(body.name()));
    seasons.saveAndFlush(season);
    if (moved) {
      weeks.createWeeks(season, clock.getZone());
    }
    String after = describe(season);
    if (!before.equals(after)) {
      log(actor, "SEASON_UPDATE", season, before, after);
    }
    return toResponse(season);
  }

  private AdminSeasonResponse updateRunning(Season season, SaveSeasonRequest body, Actor actor) {
    int shortest = season.shortestWeeksAt(Instant.now(clock), clock.getZone());
    boolean shortened = body.weeks() < season.weeks();
    if (!season.getStartDate().equals(body.startDate())
        || body.weeks() > season.weeks()
        || (shortened && body.weeks() < shortest)) {
      throw new ApiException(
          ErrorCode.CONFLICT,
          "Mùa đang chạy chỉ rút ngắn được, còn ít nhất " + shortest + " tuần.");
    }
    String before = describe(season);
    String removed = "";
    if (shortened) {
      int schedules = weeks.deleteWeeksAfter(season.getId(), body.weeks());
      removed = schedules > 0 ? ", bỏ " + schedules + " lịch nhiệm vụ" : "";
      season.setEndDate(Season.endDateOf(season.getStartDate(), body.weeks()));
    }
    season.setName(normalize(body.name()));
    seasons.saveAndFlush(season);
    String after = describe(season);
    if (!before.equals(after)) {
      log(actor, "SEASON_UPDATE", season, before, after + removed);
    }
    return toResponse(season);
  }

  /** AC-05: chỉ xóa mùa Nháp (kèm lịch đã xếp). Mùa đã công bố thì hủy ({@link #cancel}). */
  public void delete(long id, Actor actor) {
    weeks.lockCalendar();
    Season season = find(id);
    if (season.statusAt(Instant.now(clock), clock.getZone()) != SeasonStatus.DRAFT) {
      throw new ApiException(
          ErrorCode.CONFLICT, "Chỉ xóa được mùa Nháp. Mùa Sắp diễn ra thì dùng Hủy mùa.");
    }
    weeks.deleteWeeksAfter(id, 0);
    String before = describe(season);
    seasons.delete(season);
    log(actor, "SEASON_DELETE", season, before, null);
  }

  /** AC-02, BR-03: chỉ khi Chờ chốt; ghi nhật ký quản trị. */
  public AdminSeasonResponse finalizeRanking(long id, Actor actor) {
    Season season = find(id);
    Instant now = Instant.now(clock);
    if (season.statusAt(now, clock.getZone()) != SeasonStatus.PENDING_FINALIZE) {
      throw new ApiException(ErrorCode.CONFLICT, "Chỉ chốt được mùa đang Chờ chốt.");
    }
    int ranked = leaderboard.finalizeSeason(id, season.endsAt(clock.getZone()), now);
    season.setFinalizedAt(now);
    season.setFinalizedBy(actor.accountId());
    seasons.saveAndFlush(season);
    log(actor, "SEASON_FINALIZE", season, null, "Số nhóm được xếp hạng: " + ranked);
    return toResponse(season);
  }

  /** AC-03: mở poster cuối mùa cho mùa Đã chốt. */
  public AdminSeasonResponse openPoster(long id, Actor actor) {
    Season season = find(id);
    if (season.getFinalizedAt() == null || season.getPosterOpenedAt() != null) {
      throw new ApiException(
          ErrorCode.CONFLICT, "Chỉ mở poster 1 lần, sau khi mùa đã chốt bảng xếp hạng.");
    }
    season.setPosterOpenedAt(Instant.now(clock));
    seasons.saveAndFlush(season);
    // TODO APP-39 (AC-03): gửi thông báo "Poster mùa đã sẵn sàng" cho người đủ điều kiện
    log(actor, "SEASON_POSTER_OPEN", season, null, null);
    return toResponse(season);
  }

  /** V-01, BR-02: các mùa của một thành phố không chồng lấn; được sát nhau (AT-02, QĐ-77). */
  private void checkDates(long cityId, LocalDate start, int weekCount, Long excludeId) {
    LocalDate end = Season.endDateOf(start, weekCount);
    boolean overlaps =
        seasons.findByDeletedFalseOrderByStartDateDesc().stream()
            .filter(s -> s.getCityId() == cityId && !s.getId().equals(excludeId))
            .filter(s -> s.getCancelledAt() == null)
            .anyMatch(s -> !s.getStartDate().isAfter(end) && !s.getEndDate().isBefore(start));
    if (overlaps) {
      throw new BusinessException(MsgCode.MSG_A19_01, HttpStatus.UNPROCESSABLE_CONTENT);
    }
  }

  private Season find(long id) {
    return seasons
        .findByIdForUpdate(id)
        .orElseThrow(() -> new NotFoundException("Không có mùa " + id));
  }

  private void requireUpcoming(Season season) {
    if (season.statusAt(Instant.now(clock), clock.getZone()) != SeasonStatus.UPCOMING) {
      throw new ApiException(
          ErrorCode.CONFLICT, "Mùa đã kết thúc hoặc đã hủy, không sửa, không xóa được.");
    }
  }

  private void requireNoSchedule(long id) {
    if (weeks.hasSchedule(id)) {
      throw new ApiException(
          ErrorCode.CONFLICT, "Mùa đã xếp lịch nhiệm vụ, không đổi ngày hay xóa được.");
    }
  }

  private AdminSeasonResponse toResponse(Season s) {
    SeasonStatus status = s.statusAt(Instant.now(clock), clock.getZone());
    boolean editable =
        status == SeasonStatus.DRAFT
            || (status == SeasonStatus.UPCOMING && !weeks.hasSchedule(s.getId()));
    return new AdminSeasonResponse(
        s.getId(),
        s.getCityId(),
        cityName(s),
        s.getName(),
        s.getStartDate(),
        s.getEndDate(),
        s.weeks(),
        s.shortestWeeksAt(Instant.now(clock), clock.getZone()),
        status,
        s.getFinalizedAt(),
        s.getPosterOpenedAt(),
        editable,
        status == SeasonStatus.DRAFT);
  }

  private static String normalize(String name) {
    return name.trim().replaceAll("\\s+", " ");
  }

  private String cityName(Season s) {
    return cities.find(s.getCityId()).map(CitySummary::name).orElse("");
  }

  private String describe(Season s) {
    return "%s, %s (%s – %s)"
        .formatted(
            s.getName(), cityName(s), DATE.format(s.getStartDate()), DATE.format(s.getEndDate()));
  }

  private void log(Actor actor, String action, Season season, String before, String after) {
    audit.logChange(
        actor.accountId(),
        actor.role(),
        actor.ipAddress(),
        action,
        TARGET_TYPE,
        String.valueOf(season.getId()),
        before,
        after,
        season.getName() + " (" + cityName(season) + ")");
  }
}
