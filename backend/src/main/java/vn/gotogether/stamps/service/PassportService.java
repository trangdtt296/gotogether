package vn.gotogether.stamps.service;

import java.time.Clock;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.cities.api.CityApi;
import vn.gotogether.cities.api.CityApi.CitySummary;
import vn.gotogether.groups.api.GroupApi;
import vn.gotogether.groups.api.GroupApi.ActiveGroup;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.stamps.api.StampApi;
import vn.gotogether.stamps.dto.response.PassportResponse;
import vn.gotogether.stamps.dto.response.PassportResponse.PassportOption;
import vn.gotogether.stamps.dto.response.PassportResponse.PassportSlot;
import vn.gotogether.stamps.dto.response.PassportResponse.PassportStamp;
import vn.gotogether.stamps.dto.response.PassportResponse.PassportWeek;
import vn.gotogether.stamps.dto.response.PassportResponse.WeekStatus;
import vn.gotogether.stamps.repository.StampRepository;
import vn.gotogether.stamps.repository.StampRepository.StampRow;
import vn.gotogether.stamps.repository.StampRepository.WeekRow;
import vn.gotogether.users.api.UserAccountApi;

/** APP-22 Hộ chiếu của tôi và việc trao tem. */
@Service
@RequiredArgsConstructor
public class PassportService implements StampApi {

  private static final List<String> SLOTS = List.of("EASY", "MEDIUM", "HARD");

  private final StampRepository repository;
  private final UserAccountApi users;
  private final CityApi cities;
  private final GroupApi groups;
  private final BadgeService badges;
  private final SystemParameterApi params;
  private final Clock clock;

  @Override
  @Transactional
  public void award(Award award) {
    repository.insert(award);
    // APP-26 BR-02: vừa có tem mới thì xét huy hiệu cho từng thành viên
    award.userIds().forEach(badges::evaluate);
  }

  @Override
  @Transactional
  public List<Long> revoke(long completionId) {
    return repository.revoke(completionId);
  }

  /**
   * @param cityId thành phố đang xem; {@code null} lấy thành phố chính trong hồ sơ
   * @param seasonId mùa đang chọn; {@code null} hoặc không thuộc thành phố thì lấy mùa đang diễn ra
   */
  @Transactional(readOnly = true)
  public PassportResponse passport(long userId, Long cityId, Long seasonId) {
    Instant now = Instant.now(clock);
    var profile =
        users
            .findProfile(userId)
            .orElseThrow(() -> new BusinessException(MsgCode.MSG_01_04, HttpStatus.UNAUTHORIZED));
    List<CitySummary> all = cities.list();
    long city =
        pick(all, cityId).or(() -> pick(all, profile.mainCityId())).orElse(all.getFirst().id());

    var seasons = repository.seasons(userId, city, now);
    Long season =
        Optional.ofNullable(seasonId)
            .filter(id -> seasons.stream().anyMatch(s -> s.id() == id))
            .or(() -> repository.runningSeason(city, now))
            .orElse(seasons.isEmpty() ? null : seasons.getFirst().id());

    List<ActiveGroup> mine = groups.activeGroups(userId);
    boolean groupHere = mine.stream().anyMatch(g -> g.cityId() == city);
    List<WeekRow> weeks = season == null ? List.of() : repository.weeks(season);
    List<StampRow> stamps = season == null ? List.of() : repository.stamps(userId, season);
    Integer current = null;
    List<StampRepository.ScheduledRow> open = List.of();
    for (WeekRow w : weeks) {
      if (status(w, now) == WeekStatus.CURRENT) {
        current = w.weekNo();
        if (groupHere) {
          open = repository.scheduled(w.id());
        }
      }
    }

    var scheduled = open;
    List<PassportWeek> result =
        weeks.reversed().stream().map(w -> week(w, status(w, now), stamps, scheduled)).toList();
    return new PassportResponse(
        profile.displayName(),
        city,
        all.stream().map(c -> new PassportOption(c.id(), c.name())).toList(),
        season,
        seasons.stream().map(s -> new PassportOption(s.id(), s.name())).toList(),
        weeks.size(),
        current,
        stamps.size(),
        // APP-22 BR-09: nút Poster mùa của tôi hiện khi đủ số tem tối thiểu (APP-25 BR-01)
        params.getInt(ParamKey.COMMUNITY_POSTER_MIN_STAMPS),
        !mine.isEmpty(),
        result);
  }

  private static Optional<Long> pick(List<CitySummary> all, Long id) {
    return all.stream().map(CitySummary::id).filter(c -> c.equals(id)).findFirst();
  }

  private static WeekStatus status(WeekRow w, Instant now) {
    if (now.isBefore(w.startAt())) {
      return WeekStatus.FUTURE;
    }
    return now.isBefore(w.endAt().plusSeconds(1)) ? WeekStatus.CURRENT : WeekStatus.PAST;
  }

  private static PassportWeek week(
      WeekRow w,
      WeekStatus status,
      List<StampRow> stamps,
      List<StampRepository.ScheduledRow> scheduled) {
    List<PassportSlot> slots =
        SLOTS.stream()
            .map(
                difficulty -> {
                  PassportStamp stamp =
                      stamps.stream()
                          .filter(s -> s.weekId() == w.id() && s.slot().equals(difficulty))
                          .findFirst()
                          .map(
                              s ->
                                  new PassportStamp(
                                      s.missionId(), s.missionTitle(), s.awardedAt(), s.icon()))
                          .orElse(null);
                  Long mission =
                      status == WeekStatus.CURRENT && stamp == null
                          ? scheduled.stream()
                              .filter(s -> s.slot().equals(difficulty))
                              .findFirst()
                              .map(StampRepository.ScheduledRow::missionId)
                              .orElse(null)
                          : null;
                  return new PassportSlot(difficulty, mission, stamp);
                })
            .toList();
    return new PassportWeek(w.weekNo(), status, slots);
  }
}
