package vn.gotogether.settings.service;

import java.util.List;
import java.util.Optional;
import vn.gotogether.settings.api.ParamKey;

/**
 * Hai tham số phải khớp nhau (ADM-22 BR-05, BR-08): {@code key} không được vượt {@code limit}.
 *
 * @param strict {@code true}: phải nhỏ hơn hẳn, bằng cũng không được
 */
record ParamLimit(ParamKey key, ParamKey limit, boolean strict) {

  static final List<ParamLimit> ALL =
      List.of(
          // Bằng số lần khóa thì khóa luôn, không bao giờ báo số lần còn lại
          new ParamLimit(
              ParamKey.AUTH_PASSWORD_WARN_FROM, ParamKey.AUTH_PASSWORD_MAX_FAILURES, true),
          new ParamLimit(
              ParamKey.AUTH_UNATTESTED_MAX_FAILURES, ParamKey.AUTH_DEVICE_MAX_FAILURES, false),
          new ParamLimit(ParamKey.AUTH_DEVICE_MAX_FAILURES, ParamKey.AUTH_IP_MAX_FAILURES, false),
          new ParamLimit(
              ParamKey.AUTH_OTP_DEVICE_SEND_LIMIT, ParamKey.AUTH_OTP_IP_SEND_LIMIT, false),
          new ParamLimit(ParamKey.MISSION_POINTS_EASY, ParamKey.MISSION_POINTS_MEDIUM, false),
          new ParamLimit(ParamKey.MISSION_POINTS_MEDIUM, ParamKey.MISSION_POINTS_HARD, false),
          new ParamLimit(ParamKey.GROUP_MIN_MEMBERS_FOR_MISSION, ParamKey.GROUP_MAX_MEMBERS, false),
          // Nhóm ít người nhất được làm nhiệm vụ phải chụp đủ số khuôn mặt
          new ParamLimit(
              ParamKey.MISSION_MIN_FACES, ParamKey.GROUP_MIN_MEMBERS_FOR_MISSION, false));

  static Optional<ParamLimit> of(ParamKey key) {
    return ALL.stream().filter(l -> l.key == key).findFirst();
  }

  boolean allows(int value, int limitValue) {
    return strict ? value < limitValue : value <= limitValue;
  }
}
