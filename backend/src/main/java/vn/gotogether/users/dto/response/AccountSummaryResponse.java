package vn.gotogether.users.dto.response;

/**
 * Thông tin tài khoản ở mục "Tài khoản" của APP-42 (STT 2, STT 9).
 *
 * @param username tên đăng nhập; tài khoản Google / Apple chưa đặt thì có thể trống
 * @param email email tài khoản
 * @param hasPassword tài khoản đã có mật khẩu: hiện "Đổi mật khẩu", chưa có thì "Tạo mật khẩu"
 *     (BR-09 của APP-42)
 */
public record AccountSummaryResponse(String username, String email, boolean hasPassword) {}
