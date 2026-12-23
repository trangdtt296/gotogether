package vn.gotogether.stamps.api;

import java.time.Instant;
import java.util.List;

/** Trao tem vào hộ chiếu (APP-22), module khác gọi qua đây. */
public interface StampApi {

  /**
   * Trao tem cho từng thành viên của lượt hoàn thành. Người đã có tem của nhiệm vụ này thì bỏ qua
   * (BR-06 của APP-22, QĐ-52).
   */
  void award(Award award);

  /**
   * Gỡ tem của một lượt bị admin hủy (BR-08 của APP-22). Huy hiệu đã trao giữ nguyên (BR-02 của
   * APP-26).
   *
   * @return người vừa bị gỡ tem
   */
  List<Long> revoke(long completionId);

  record Award(
      long completionId,
      long missionId,
      long cityId,
      long seasonId,
      long seasonWeekId,
      String groupName,
      Instant awardedAt,
      List<Long> userIds) {}
}
