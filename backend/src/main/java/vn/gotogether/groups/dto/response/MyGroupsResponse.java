package vn.gotogether.groups.dto.response;

import java.util.List;

/**
 * Tab "Nhóm" (APP-11).
 *
 * @param minMembers số thành viên tối thiểu để làm nhiệm vụ (ADM-22, BR-05)
 * @param maxMembers số thành viên tối đa (ADM-22, BR-05)
 * @param groups nhóm có hoạt động gần nhất đứng đầu (BR-02)
 * @param pendingRequests yêu cầu vào nhóm đang chờ trưởng nhóm duyệt (APP-14 bước 5)
 * @param dissolvedGroupIds nhóm đã bị trưởng nhóm giải tán khi người này còn ở trong (APP-46 E2)
 */
public record MyGroupsResponse(
    int minMembers,
    int maxMembers,
    List<MyGroup> groups,
    List<PendingRequest> pendingRequests,
    List<Long> dissolvedGroupIds) {

  public record PendingRequest(
      long groupId, String groupName, String avatarUrl, String cityName, int memberCount) {}

  /**
   * Một thẻ nhóm (BR-03).
   *
   * @param avatarUrl {@code null} khi nhóm chưa có ảnh
   * @param leader người đang xem là trưởng nhóm
   * @param rank hạng trong thành phố ở mùa hiện tại; {@code null} là chưa xếp hạng (BR-04)
   */
  public record MyGroup(
      long id,
      String name,
      String avatarUrl,
      long cityId,
      String cityName,
      int memberCount,
      boolean leader,
      int weekCompletedCount,
      int seasonPoints,
      Integer rank) {}
}
