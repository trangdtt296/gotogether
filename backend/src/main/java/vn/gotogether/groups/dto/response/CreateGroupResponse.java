package vn.gotogether.groups.dto.response;

/**
 * Nhóm vừa tạo (APP-12).
 *
 * @param inviteCode mã mời 6 ký tự, cố định (BR-04)
 */
public record CreateGroupResponse(long id, String name, long cityId, String inviteCode) {}
