package vn.gotogether.missions.service;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.Optional;
import java.util.Set;
import java.util.stream.Collectors;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.cities.api.CityApi;
import vn.gotogether.cities.api.CityApi.CitySummary;
import vn.gotogether.groups.api.GroupApi;
import vn.gotogether.groups.api.GroupApi.ActiveGroup;
import vn.gotogether.missions.dto.response.HomeCityListResponse;
import vn.gotogether.missions.dto.response.HomeResponse;
import vn.gotogether.missions.dto.response.HomeResponse.MissionAreaStatus;
import vn.gotogether.missions.repository.HomeMissionRepository;
import vn.gotogether.missions.repository.HomeMissionRepository.Completion;
import vn.gotogether.missions.repository.HomeMissionRepository.Row;
import vn.gotogether.missions.repository.HomeMissionRepository.Week;
import vn.gotogether.notifications.api.NotificationApi;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.users.api.UserAccountApi;
import vn.gotogether.users.api.UserAccountApi.UserProfile;

/** Trang chủ (APP-07): thành phố đang xem, nhóm đang chọn, nhiệm vụ và tiến độ tuần. */
@Service
@RequiredArgsConstructor
public class HomeService {

  /** A6: trong khoảng này sau giờ giao tuần mà chưa đủ nhiệm vụ thì báo MSG-07-02. */
  private static final Duration ROLLOVER_WINDOW = Duration.ofMinutes(1);

  private final HomeMissionRepository missions;
  private final UserAccountApi users;
  private final CityApi cities;
  private final GroupApi groups;
  private final NotificationApi notifications;
  private final SystemParameterApi parameters;
  private final Clock clock;

  /**
   * @param chosenCityId thành phố người dùng đã tự chọn, lưu trên máy (BR-01)
   * @param latitude vị trí hiện tại khi app có quyền vị trí
   */
  @Transactional
  public HomeResponse load(long userId, Long chosenCityId, Double latitude, Double longitude) {
    Instant now = Instant.now(clock);
    UserProfile profile =
        users
            .findProfile(userId)
            .orElseThrow(() -> new BusinessException(MsgCode.MSG_01_04, HttpStatus.UNAUTHORIZED));
    Map<Long, CitySummary> all =
        cities.list().stream().collect(Collectors.toMap(CitySummary::id, c -> c));
    CitySummary nearby = cityAt(latitude, longitude);
    // BR-01: đã tự chọn → theo vị trí → thành phố chính trong hồ sơ
    CitySummary city =
        Optional.ofNullable(chosenCityId)
            .map(all::get)
            .or(() -> Optional.ofNullable(nearby))
            .or(() -> Optional.ofNullable(profile.mainCityId()).map(all::get))
            .orElseGet(() -> cities.list().getFirst());

    List<ActiveGroup> mine = groups.activeGroups(userId);
    // BR-04: nhóm đang chọn là nhóm của thành phố đang xem
    Long groupId =
        mine.stream()
            .filter(g -> g.cityId() == city.id())
            .map(ActiveGroup::id)
            .findFirst()
            .orElse(null);

    Week week = missions.currentWeek(city.id(), now).orElse(null);
    List<Row> rows = week == null ? List.of() : missions.scheduled(week.id(), city.id());
    List<Completion> done =
        week == null || groupId == null ? List.of() : missions.completions(week.id(), groupId);
    Set<Long> doneSchedules = done.stream().map(Completion::scheduleId).collect(Collectors.toSet());

    return new HomeResponse(
        Objects.requireNonNullElse(profile.displayName(), ""),
        toCity(city),
        nearby == null || nearby.id() == city.id() ? null : toCity(nearby),
        mine.stream()
            .map(
                g ->
                    new HomeResponse.HomeGroup(
                        g.id(),
                        g.name(),
                        g.avatarUrl(),
                        toCity(all.get(g.cityId())),
                        g.memberCount()))
            .toList(),
        groupId,
        groupId == null && groups.hasPendingRequest(userId, city.id()),
        parameters.getInt(ParamKey.GROUP_MAX_MEMBERS),
        rows.stream().map(r -> toMission(r, city, doneSchedules)).toList(),
        week == null ? MissionAreaStatus.NO_SEASON : areaStatus(rows.size(), week, now),
        done.stream().mapToInt(Completion::points).sum(),
        week == null ? null : week.endAt(),
        missions.nextWeekStart(city.id(), now).orElse(null),
        now,
        notifications.countUnread(userId),
        new HomeResponse.HomeMissionPoints(
            parameters.getInt(ParamKey.MISSION_POINTS_EASY),
            parameters.getInt(ParamKey.MISSION_POINTS_MEDIUM),
            parameters.getInt(ParamKey.MISSION_POINTS_HARD)));
  }

  /** APP-08: thành phố theo thứ tự admin đặt (BR-01), số nhiệm vụ tuần này, vị trí (BR-03). */
  @Transactional(readOnly = true)
  public HomeCityListResponse cityOptions(Double latitude, Double longitude) {
    Instant now = Instant.now(clock);
    CitySummary nearby = cityAt(latitude, longitude);
    return new HomeCityListResponse(
        cities.list().stream()
            .map(
                c ->
                    new HomeCityListResponse.HomeCityOption(
                        c.id(),
                        c.name(),
                        missions
                            .currentWeek(c.id(), now)
                            .map(w -> missions.scheduled(w.id(), c.id()).size())
                            .orElse(null)))
            .toList(),
        nearby == null ? null : nearby.id());
  }

  private static MissionAreaStatus areaStatus(int count, Week week, Instant now) {
    if (count >= 3) {
      return MissionAreaStatus.READY;
    }
    return now.isBefore(week.startAt().plus(ROLLOVER_WINDOW))
        ? MissionAreaStatus.WEEK_ROLLOVER
        : MissionAreaStatus.INCOMPLETE;
  }

  /** Thành phố có ranh giới chứa vị trí hiện tại; thành phố chưa gán tỉnh thì bỏ qua. */
  private CitySummary cityAt(Double latitude, Double longitude) {
    if (latitude == null || longitude == null) {
      return null;
    }
    return cities.list().stream()
        .filter(c -> cities.bounds(c.id()).isPresent())
        .filter(c -> cities.containsPoint(c.id(), latitude, longitude))
        .findFirst()
        .orElse(null);
  }

  private HomeResponse.HomeMission toMission(Row row, CitySummary city, Set<Long> doneSchedules) {
    boolean cityFree = "CITY_FREE".equals(row.missionType());
    ParamKey points =
        switch (row.slot()) {
          case "EASY" -> ParamKey.MISSION_POINTS_EASY;
          case "MEDIUM" -> ParamKey.MISSION_POINTS_MEDIUM;
          default -> ParamKey.MISSION_POINTS_HARD;
        };
    return new HomeResponse.HomeMission(
        row.missionId(),
        row.slot(),
        parameters.getInt(points),
        row.title(),
        cityFree,
        cityFree || row.address() == null ? city.name() : row.address(),
        doneSchedules.contains(row.scheduleId()));
  }

  private static HomeResponse.HomeCity toCity(CitySummary city) {
    return new HomeResponse.HomeCity(city.id(), city.name());
  }
}
