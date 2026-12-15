package vn.gotogether.groups.api;

import java.util.List;

/** Thông tin nhóm cho module khác. */
public interface GroupApi {

  /** Số nhóm người dùng đang tham gia (3 ô số ở APP-40). */
  int countActiveGroups(long userId);

  /** Các nhóm người dùng đang tham gia, mỗi thành phố tối đa 1 (APP-07 BR-04). */
  List<ActiveGroup> activeGroups(long userId);

  /** Mã các thành viên đang còn trong nhóm (danh sách người nhận tem chụp lại, APP-19 BR-02). */
  List<Long> activeMemberIds(long groupId);

  /** Đang có yêu cầu vào nhóm chờ duyệt ở thành phố này (APP-07 A3, GT-038). */
  boolean hasPendingRequest(long userId, long cityId);

  /**
   * @param avatarUrl ảnh nhóm; {@code null} thì app dùng avatar mặc định (APP-07 BR-12)
   */
  record ActiveGroup(long id, String name, String avatarUrl, long cityId, int memberCount) {}
}
