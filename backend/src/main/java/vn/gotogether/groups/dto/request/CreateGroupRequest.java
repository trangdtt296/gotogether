package vn.gotogether.groups.dto.request;

/**
 * Tạo nhóm (APP-12). Kiểm tra ở service để trả đúng mã MSG.
 *
 * @param name tên nhóm (V-01, V-02, V-03)
 * @param cityId thành phố của nhóm (V-05); không đổi được sau khi tạo (BR-08)
 * @param avatarKey khóa ảnh do {@code POST /app/groups/avatar} cấp; {@code null} khi không có ảnh
 * @param leaveGroupId nhóm cũ cùng thành phố người dùng đồng ý rời ở MSG-12-09 (A2)
 */
public record CreateGroupRequest(String name, Long cityId, String avatarKey, Long leaveGroupId) {}
