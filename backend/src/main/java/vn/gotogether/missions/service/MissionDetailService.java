package vn.gotogether.missions.service;

import java.time.Clock;
import java.time.Instant;
import java.util.List;
import java.util.Objects;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.cities.api.CityApi;
import vn.gotogether.cities.api.CityApi.CitySummary;
import vn.gotogether.groups.api.GroupApi;
import vn.gotogether.groups.api.GroupApi.ActiveGroup;
import vn.gotogether.missions.api.StampIconApi;
import vn.gotogether.missions.api.StampIconApi.StampIconOption;
import vn.gotogether.missions.dto.response.AppMissionResponse;
import vn.gotogether.missions.dto.response.AppMissionResponse.AppMissionArea;
import vn.gotogether.missions.dto.response.AppMissionResponse.AppMissionGroup;
import vn.gotogether.missions.dto.response.AppMissionResponse.AppMissionStatus;
import vn.gotogether.missions.repository.MissionDetailRepository;
import vn.gotogether.missions.repository.MissionDetailRepository.Detail;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.users.api.UserAccountApi;
import vn.gotogether.users.api.UserAccountApi.UserProfile;

/** Chi tiết nhiệm vụ (APP-09). */
@Service
@RequiredArgsConstructor
public class MissionDetailService {

  private final MissionDetailRepository missions;
  private final CityApi cities;
  private final GroupApi groups;
  private final UserAccountApi users;
  private final SystemParameterApi parameters;
  private final StampIconApi stampIcons;
  private final Clock clock;

  // Không để readOnly: hasPendingRequest đóng các yêu cầu vào nhóm quá hạn (APP-16 BR-10)
  @Transactional
  public AppMissionResponse load(long userId, long missionId) {
    Instant now = Instant.now(clock);
    Detail m =
        missions
            .find(missionId, now)
            // V-01
            .orElseThrow(() -> new BusinessException(MsgCode.MSG_09_03, HttpStatus.NOT_FOUND));
    CitySummary city =
        cities
            .find(m.cityId())
            .orElseThrow(() -> new BusinessException(MsgCode.MSG_09_03, HttpStatus.NOT_FOUND));
    boolean singlePoint = !"CITY_FREE".equals(m.missionType());

    List<ActiveGroup> mine = groups.activeGroups(userId);
    // BR-06, BR-10: chỉ nhóm ở thành phố của nhiệm vụ mới làm được
    ActiveGroup group = mine.stream().filter(g -> g.cityId() == city.id()).findFirst().orElse(null);
    Instant completedAt =
        group == null ? null : missions.completedAt(m.scheduleId(), group.id()).orElse(null);
    boolean expired = now.isAfter(m.weekEndAt().plusSeconds(1));
    AppMissionStatus status = status(userId, city, group, mine, completedAt, expired);
    ActiveGroup other = status == AppMissionStatus.OTHER_CITY ? mine.getFirst() : null;

    return new AppMissionResponse(
        missionId,
        city.id(),
        city.name(),
        m.title(),
        Objects.requireNonNullElse(m.description(), ""),
        m.difficulty(),
        parameters.getInt(points(m.difficulty())),
        singlePoint,
        singlePoint ? m.address() : null,
        singlePoint ? m.latitude() : null,
        singlePoint ? m.longitude() : null,
        singlePoint ? m.radiusM() : null,
        singlePoint
            ? null
            : cities
                .bounds(city.id())
                .map(b -> new AppMissionArea(b.minLat(), b.minLng(), b.maxLat(), b.maxLng()))
                .orElse(null),
        m.weekEndAt(),
        m.proposerId() == null
            ? null
            : users.findProfile(m.proposerId()).map(UserProfile::displayName).orElse(null),
        status,
        group == null ? null : new AppMissionGroup(group.id(), group.name()),
        other == null ? null : other.name(),
        other == null ? null : cities.find(other.cityId()).map(CitySummary::name).orElse(null),
        completedAt,
        m.stampIconId() == null
            ? null
            : stampIcons.find(m.stampIconId()).map(StampIconOption::icon).orElse(null));
  }

  /** BR-05, BR-11; số người tối thiểu đọc từ tham số (ADM-22). */
  private AppMissionStatus status(
      long userId,
      CitySummary city,
      ActiveGroup group,
      List<ActiveGroup> mine,
      Instant completedAt,
      boolean expired) {
    if (completedAt != null) {
      return AppMissionStatus.COMPLETED;
    }
    if (expired) {
      return AppMissionStatus.EXPIRED;
    }
    if (group == null) {
      if (groups.hasPendingRequest(userId, city.id())) {
        return AppMissionStatus.PENDING_APPROVAL;
      }
      return mine.isEmpty() ? AppMissionStatus.NO_GROUP : AppMissionStatus.OTHER_CITY;
    }
    return group.memberCount() < parameters.getInt(ParamKey.GROUP_MIN_MEMBERS_FOR_MISSION)
        ? AppMissionStatus.NEED_MEMBERS
        : AppMissionStatus.READY;
  }

  private static ParamKey points(String difficulty) {
    return switch (difficulty) {
      case "EASY" -> ParamKey.MISSION_POINTS_EASY;
      case "MEDIUM" -> ParamKey.MISSION_POINTS_MEDIUM;
      default -> ParamKey.MISSION_POINTS_HARD;
    };
  }
}
