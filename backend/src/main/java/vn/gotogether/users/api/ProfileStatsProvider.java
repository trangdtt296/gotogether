package vn.gotogether.users.api;

/**
 * Số tem và huy hiệu cho 3 ô số ở tab Hồ sơ (APP-40). Module stamps cài đặt interface này, để
 * module users không phụ thuộc ngược vào stamps (stamps đã dùng {@link UserAccountApi}).
 */
public interface ProfileStatsProvider {

  Stats stats(long userId);

  /**
   * @param stampCount tổng tem còn hiệu lực, cùng số với APP-26
   * @param badgeCount số huy hiệu đã nhận (huy hiệu đang bật), cùng số với APP-26
   */
  record Stats(int stampCount, int badgeCount) {}
}
