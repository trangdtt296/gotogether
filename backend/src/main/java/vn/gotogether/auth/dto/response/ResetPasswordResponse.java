package vn.gotogether.auth.dto.response;

/**
 * Đã lưu mật khẩu mới (APP-50 luồng chính bước 6).
 *
 * @param passwordCreated {@code true} khi tài khoản Google / Apple chưa có mật khẩu vừa đặt mật
 *     khẩu lần đầu: không đăng xuất thiết bị nào. {@code false}: mọi phiên đăng nhập đã bị hủy
 *     (BR-06).
 */
public record ResetPasswordResponse(boolean passwordCreated) {}
