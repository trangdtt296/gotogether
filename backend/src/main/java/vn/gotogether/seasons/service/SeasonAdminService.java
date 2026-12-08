package vn.gotogether.seasons.service;

import java.time.Clock;
import java.time.DayOfWeek;
import java.time.Instant;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.time.temporal.ChronoUnit;
import java.util.List;
import java.util.Objects;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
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

/** ADM-19 Mùa chơi: danh sách, tạo, sửa / xóa mùa Sắp tới, chốt bảng xếp hạng, mở poster. */
@Service
@RequiredArgsConstructor
@Transactional
public class SeasonAdminService {

  static final String TARGET_TYPE = "SEASON";

  /** BR-02: số ngày trống giữa 2 mùa. */
  private static final long GAP_MIN = 6;

  private static final long GAP_MAX = 8;

  private static final DateTimeFormatter DATE = DateTimeFormatter.ofPattern("dd/MM/yyyy");

  private final SeasonRepository seasons;
  private final SeasonWeekRepository weeks;
  private final LeaderboardSnapshotApi leaderboard;
  private final AdminAuditLogger audit;
  private final SystemParameterApi params;
  private final Clock clock;

  /** Người thao tác, ghi vào nhật ký quản trị (ADM-25). */
  public record Actor(String accountId, String role, String ipAddress) {}

  @Transactional(readOnly = true)
  public List<AdminSeasonResponse> list() {
    List<Season> all = seasons.findByDeletedFalseOrderByStartDateDesc();
    return all.stream().map(s -> toResponse(s, isLast(s, all))).toList();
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
    checkDates(body.startDate(), body.weeks(), null);
    Season season = new Season();
    season.setName(normalize(body.name()));
    season.setStartDate(body.startDate());
    season.setEndDate(Season.endDateOf(body.startDate(), body.weeks()));
    seasons.saveAndFlush(season);
    weeks.createWeeks(season, clock.getZone());
    log(actor, "SEASON_CREATE", season, null, describe(season));
    return toResponse(season);
  }

  /** AC-04: sửa mùa Sắp tới; mùa Đang chạy chỉ đổi tên hoặc kết thúc sớm hơn (QĐ-74). */
  public AdminSeasonResponse update(long id, SaveSeasonRequest body, Actor actor) {
    weeks.lockCalendar();
    Season season = find(id);
    SeasonStatus status = season.statusAt(Instant.now(clock), clock.getZone());
    if (status == SeasonStatus.RUNNING) {
      return updateRunning(season, body, actor);
    }
    requireUpcoming(season);
    String before = describe(season);
    boolean moved =
        !Objects.equals(season.getStartDate(), body.startDate()) || season.weeks() != body.weeks();
    if (moved) {
      requireNoSchedule(id);
      checkDates(body.startDate(), body.weeks(), id);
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

  /** Xóa mùa Sắp tới cuối cùng, để khoảng cách giữa các mùa còn lại không đổi (BR-02). */
  public void delete(long id, Actor actor) {
    weeks.lockCalendar();
    Season season = findUpcoming(id);
    requireNoSchedule(id);
    if (!isLast(season, seasons.findByDeletedFalseOrderByStartDateDesc())) {
      throw new ApiException(ErrorCode.CONFLICT, "Chỉ xóa được mùa cuối cùng. Xóa mùa sau trước.");
    }
    String before = describe(season);
    weeks.deleteWeeks(id);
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

  /** V-01, BR-01, BR-02: Thứ Hai, không chồng lấn, cách mùa liền kề 6–8 ngày (AT-02). */
  private void checkDates(LocalDate start, int weekCount, Long excludeId) {
    boolean valid = start.getDayOfWeek() == DayOfWeek.MONDAY;
    List<Season> others =
        seasons.findByDeletedFalseOrderByStartDateDesc().stream()
            .filter(s -> !s.getId().equals(excludeId))
            .toList();
    // others xếp mới → cũ: mùa trước gần nhất là phần tử đầu, mùa sau gần nhất là phần tử cuối
    Season previous =
        others.stream().filter(s -> !s.getStartDate().isAfter(start)).findFirst().orElse(null);
    Season next =
        others.stream()
            .filter(s -> s.getStartDate().isAfter(start))
            .reduce((first, second) -> second)
            .orElse(null);
    if (previous != null) {
      valid &= validGap(previous.getEndDate(), start);
    }
    if (next != null) {
      valid &= validGap(Season.endDateOf(start, weekCount), next.getStartDate());
    }
    if (!valid) {
      throw new BusinessException(MsgCode.MSG_A19_01, HttpStatus.UNPROCESSABLE_CONTENT);
    }
  }

  private static boolean validGap(LocalDate end, LocalDate nextStart) {
    long gap = ChronoUnit.DAYS.between(end, nextStart) - 1;
    return gap >= GAP_MIN && gap <= GAP_MAX;
  }

  private Season find(long id) {
    return seasons
        .findByIdForUpdate(id)
        .orElseThrow(() -> new NotFoundException("Không có mùa " + id));
  }

  private Season findUpcoming(long id) {
    Season season = find(id);
    requireUpcoming(season);
    return season;
  }

  private void requireUpcoming(Season season) {
    if (season.statusAt(Instant.now(clock), clock.getZone()) != SeasonStatus.UPCOMING) {
      throw new ApiException(ErrorCode.CONFLICT, "Mùa đã kết thúc không sửa, không xóa được.");
    }
  }

  private void requireNoSchedule(long id) {
    if (weeks.hasSchedule(id)) {
      throw new ApiException(
          ErrorCode.CONFLICT, "Mùa đã xếp lịch nhiệm vụ, không đổi ngày hay xóa được.");
    }
  }

  private static boolean isLast(Season season, List<Season> newestFirst) {
    return !newestFirst.isEmpty() && newestFirst.getFirst().getId().equals(season.getId());
  }

  private AdminSeasonResponse toResponse(Season season) {
    return toResponse(season, isLast(season, seasons.findByDeletedFalseOrderByStartDateDesc()));
  }

  private AdminSeasonResponse toResponse(Season s, boolean last) {
    SeasonStatus status = s.statusAt(Instant.now(clock), clock.getZone());
    boolean editable = status == SeasonStatus.UPCOMING && !weeks.hasSchedule(s.getId());
    return new AdminSeasonResponse(
        s.getId(),
        s.getName(),
        s.getStartDate(),
        s.getEndDate(),
        s.weeks(),
        s.shortestWeeksAt(Instant.now(clock), clock.getZone()),
        status,
        s.getFinalizedAt(),
        s.getPosterOpenedAt(),
        editable,
        editable && last);
  }

  private static String normalize(String name) {
    return name.trim().replaceAll("\\s+", " ");
  }

  private static String describe(Season s) {
    return "%s (%s – %s)"
        .formatted(s.getName(), DATE.format(s.getStartDate()), DATE.format(s.getEndDate()));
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
        season.getName());
  }
}
