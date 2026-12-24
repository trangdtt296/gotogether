package vn.gotogether.moderation.dto.response;

import java.time.Instant;
import java.util.List;

/**
 * Chi tiết nhóm (ADM-17 luồng chính 2).
 *
 * @param avatarUrl {@code null} khi chưa có ảnh hoặc ảnh đã bị ẩn
 * @param members nhóm hoạt động: thành viên hiện tại; nhóm đã giải tán: thành viên lúc giải tán
 * @param seasonRank {@code null} khi nhóm chưa xếp hạng ở mùa đang chạy
 * @param finalRanks hạng ở các bảng đã chốt, mùa mới trước (BR-02)
 */
public record AdminGroupDetail(
    long id,
    String name,
    String inviteCode,
    String cityName,
    String avatarUrl,
    boolean avatarHidden,
    Instant createdAt,
    String status,
    Instant dissolvedAt,
    int maxMembers,
    int pendingRequestCount,
    int seasonPoints,
    Integer seasonRank,
    int completionCount,
    int stampCount,
    List<AdminGroupMember> members,
    List<AdminGroupFinalRank> finalRanks) {

  /**
   * @param completionCount số lượt còn hợp lệ của nhóm mà người này tham gia
   * @param accountDeleted tài khoản đã xóa, không mở được ở ADM-16
   */
  public record AdminGroupMember(
      long userId,
      String username,
      String displayName,
      boolean leader,
      Instant joinedAt,
      int completionCount,
      boolean accountDeleted) {}

  public record AdminGroupFinalRank(
      long seasonId, String seasonName, String groupName, int rank, int points) {}
}
