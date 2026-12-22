package vn.gotogether.groups.dto.response;

/**
 * Thẻ nhóm ở APP-14; không có danh sách thành viên (QĐ-38).
 *
 * @param avatarUrl {@code null} khi nhóm chưa có ảnh
 * @param alreadyMember người xem đã ở nhóm này (A2)
 * @param currentGroup nhóm khác người xem đang ở trong cùng thành phố (A4); {@code null} khi không
 *     có
 */
public record GroupPreviewResponse(
    long id,
    String name,
    String avatarUrl,
    int memberCount,
    long cityId,
    String cityName,
    String leaderName,
    boolean alreadyMember,
    CurrentGroup currentGroup) {

  public record CurrentGroup(long id, String name) {}
}
