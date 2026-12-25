package vn.gotogether.groups.dto.response;

/**
 * Một nhóm người dùng đang làm trưởng, để báo trước khi xóa tài khoản (APP-42 BR-07).
 *
 * @param successorName người sẽ tự nhận quyền (APP-16 BR-08); {@code null} khi nhóm chỉ còn người
 *     này nên sẽ giải tán
 */
public record LeadershipHandoverResponse(String groupName, String successorName) {}
