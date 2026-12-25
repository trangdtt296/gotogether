package vn.gotogether.groups.dto.request;

/**
 * Xem trước hoặc xin vào nhóm theo mã (APP-14). Kiểm tra ở service để trả đúng mã MSG.
 *
 * @param code mã nhóm, không phân biệt hoa thường (BR-01)
 * @param deviceId mã thiết bị của app, để đếm số lần thử sai theo thiết bị (BR-07)
 * @param leaveGroupId nhóm cũ cùng thành phố người dùng đồng ý rời ở MSG-14-07; bỏ qua khi xem
 *     trước
 * @param successorId người nhận quyền trưởng nhóm ở nhóm cũ, bắt buộc khi người gửi là trưởng nhóm
 *     và nhóm còn người khác (A4)
 */
public record JoinGroupRequest(String code, String deviceId, Long leaveGroupId, Long successorId) {}
