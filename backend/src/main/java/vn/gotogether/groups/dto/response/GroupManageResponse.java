package vn.gotogether.groups.dto.response;

import java.time.Instant;
import java.util.List;

/**
 * Màn Quản lý nhóm (APP-16).
 *
 * @param leader người đang xem là trưởng nhóm
 * @param members trưởng nhóm đứng đầu, còn lại theo thứ tự vào nhóm
 * @param requests yêu cầu chờ duyệt, chỉ trưởng nhóm có (BR-01)
 */
public record GroupManageResponse(
    long id,
    String name,
    String avatarUrl,
    int maxMembers,
    boolean leader,
    List<ManagedMember> members,
    List<JoinRequest> requests) {

  public record ManagedMember(
      long userId, String name, String avatarUrl, boolean leader, boolean me) {}

  /**
   * @param wasRemovedBefore hiện nhãn “Đã từng bị xóa khỏi nhóm” (BR-10)
   */
  public record JoinRequest(
      long id, String name, String avatarUrl, Instant requestedAt, boolean wasRemovedBefore) {}
}
