package vn.gotogether.checkins.service;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.checkins.dto.request.CheckinRequest;
import vn.gotogether.checkins.dto.response.CheckinResponse;
import vn.gotogether.checkins.repository.CheckinRepository;
import vn.gotogether.checkins.repository.CheckinRepository.Target;
import vn.gotogether.cities.api.CityApi;
import vn.gotogether.groups.api.GroupApi;
import vn.gotogether.groups.api.GroupApi.ActiveGroup;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.MsgCode;

/** Check-in nhiệm vụ (APP-17). Máy chủ kiểm tra lại mọi điều kiện (V-01..V-10). */
@Service
@RequiredArgsConstructor
public class CheckinService {

  private static final double EARTH_RADIUS_M = 6_371_000;

  private final CheckinRepository repository;
  private final CityApi cities;
  private final GroupApi groups;
  private final SystemParameterApi parameters;
  private final Clock clock;

  @Transactional
  public CheckinResponse checkin(long userId, long missionId, CheckinRequest req) {
    Instant now = Instant.now(clock);
    if (req.groupId() == null
        || req.latitude() == null
        || req.longitude() == null
        || req.accuracyM() == null
        || Math.abs(req.latitude()) > 90
        || Math.abs(req.longitude()) > 180) {
      throw new BusinessException(MsgCode.MSG_17_03, HttpStatus.BAD_REQUEST);
    }
    // V-05: nhiệm vụ còn phát hành, tuần chưa đóng
    Target t =
        repository
            .findTarget(missionId, now)
            .orElseThrow(() -> new BusinessException(MsgCode.MSG_21_05, HttpStatus.NOT_FOUND));
    if (now.isAfter(t.weekEndAt().plusSeconds(1))) {
      throw new BusinessException(MsgCode.MSG_21_05, HttpStatus.CONFLICT);
    }
    // V-07, V-08: còn là thành viên nhóm cùng thành phố, nhóm còn từ 2 người
    ActiveGroup group =
        groups.activeGroups(userId).stream()
            .filter(g -> g.id() == req.groupId() && g.cityId() == t.cityId())
            .findFirst()
            .orElseThrow(() -> new BusinessException(MsgCode.MSG_21_07, HttpStatus.FORBIDDEN));
    if (group.memberCount() < parameters.getInt(ParamKey.GROUP_MIN_MEMBERS_FOR_MISSION)) {
      throw new BusinessException(MsgCode.MSG_21_10, HttpStatus.CONFLICT);
    }
    // V-06, BR-08: người đầu tiên hoàn thành thắng
    var taken = repository.completion(t.scheduleId(), group.id());
    if (taken.isPresent()) {
      throw GroupAlreadyCompleted.of(taken.get(), clock);
    }
    // V-04, BR-05
    if (Boolean.TRUE.equals(req.mocked())) {
      throw new BusinessException(MsgCode.MSG_21_03, HttpStatus.UNPROCESSABLE_CONTENT);
    }
    // V-02, BR-03
    if (req.accuracyM() < 0
        || req.accuracyM() > parameters.getInt(ParamKey.MISSION_CHECKIN_MAX_ACCURACY_M)) {
      throw new BusinessException(MsgCode.MSG_17_02, HttpStatus.UNPROCESSABLE_CONTENT);
    }
    // V-03, BR-01, BR-02
    Integer distance = null;
    if ("CITY_FREE".equals(t.missionType())) {
      if (!cities.containsPoint(t.cityId(), req.latitude(), req.longitude())) {
        throw new BusinessException(MsgCode.MSG_21_01, HttpStatus.UNPROCESSABLE_CONTENT);
      }
    } else {
      int radius =
          t.radiusM() != null ? t.radiusM() : parameters.getInt(ParamKey.MISSION_DEFAULT_RADIUS_M);
      double d = distanceM(req.latitude(), req.longitude(), t.latitude(), t.longitude());
      distance = (int) Math.round(d);
      if (d > radius) {
        throw new BusinessException(MsgCode.MSG_21_01, HttpStatus.UNPROCESSABLE_CONTENT)
            .param("x", distance)
            .param("bán kính", radius);
      }
    }
    // V-10, BR-13, BR-06: hạn gửi ảnh = min(cửa sổ, hạn chót tuần); còn ít hơn cửa sổ thì từ chối
    Duration window = Duration.ofSeconds(parameters.getInt(ParamKey.MISSION_CAPTURE_SECONDS));
    Instant deadline = now.plus(window);
    if (deadline.isAfter(t.weekEndAt().plusSeconds(1))) {
      throw new BusinessException(MsgCode.MSG_21_12, HttpStatus.CONFLICT);
    }
    // BR-07 của APP-18: giữ số lúc check-in cho cả lượt (ADM-22 BR-02)
    int minFaces = parameters.getInt(ParamKey.MISSION_MIN_FACES);
    long attemptId =
        repository.insertAttempt(
            t.scheduleId(),
            missionId,
            group.id(),
            userId,
            now,
            req.latitude(),
            req.longitude(),
            req.accuracyM(),
            deadline,
            minFaces);
    return new CheckinResponse(attemptId, now, deadline, distance, minFaces);
  }

  /** Khoảng cách haversine (m). */
  static double distanceM(double lat1, double lng1, double lat2, double lng2) {
    double dLat = Math.toRadians(lat2 - lat1);
    double dLng = Math.toRadians(lng2 - lng1);
    double a =
        Math.sin(dLat / 2) * Math.sin(dLat / 2)
            + Math.cos(Math.toRadians(lat1))
                * Math.cos(Math.toRadians(lat2))
                * Math.sin(dLng / 2)
                * Math.sin(dLng / 2);
    return 2 * EARTH_RADIUS_M * Math.asin(Math.sqrt(a));
  }
}
