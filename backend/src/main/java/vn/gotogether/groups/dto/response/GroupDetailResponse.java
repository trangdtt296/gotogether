package vn.gotogether.groups.dto.response;

import java.util.List;

/**
 * Trang chung của nhóm (APP-15).
 *
 * @param avatarUrl {@code null} khi nhóm chưa có ảnh
 * @param minMembers dưới số này thì app thay 3 ô số bằng thẻ mời bạn (A1)
 * @param leader người đang xem là trưởng nhóm
 * @param rank hạng trong thành phố ở mùa hiện tại; {@code null} là chưa xếp hạng
 * @param members trưởng nhóm đứng đầu, còn lại theo thứ tự vào nhóm (BR-01)
 * @param justJoined lần đầu mở nhóm sau khi được duyệt (MSG-14-01)
 */
public record GroupDetailResponse(
    long id,
    String name,
    String avatarUrl,
    long cityId,
    String cityName,
    int minMembers,
    int maxMembers,
    boolean leader,
    int weekCompletedCount,
    int seasonPoints,
    Integer rank,
    List<Member> members,
    boolean justJoined) {

  /**
   * @param avatarUrl {@code null} khi chưa có ảnh hoặc ảnh đã bị ẩn
   * @param me người đang xem
   */
  public record Member(String name, String avatarUrl, boolean leader, boolean me) {}
}
