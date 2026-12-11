package vn.gotogether.users.dto.response;

/**
 * Thông tin tài khoản ở mục "Tài khoản" của APP-42 (STT 2, STT 9).
 *
 * @param username tên đăng nhập; tài khoản Google / Apple chưa đặt thì có thể trống
 * @param email email tài khoản
 * @param hasPassword tài khoản đã có mật khẩu: hiện "Đổi mật khẩu", chưa có thì "Tạo mật khẩu"
 *     (BR-09 của APP-42)
 * @param googleLinked đã liên kết Google (STT 10)
 * @param googleEmail email Google đã liên kết, {@code null} khi chưa liên kết
 * @param identityCount số liên kết Google / Apple; tài khoản chưa có mật khẩu chỉ còn 1 liên kết
 *     thì không hủy được (BR-02, MSG-42-07)
 */
public record AccountSummaryResponse(
    String username,
    String email,
    boolean hasPassword,
    boolean googleLinked,
    String googleEmail,
    int identityCount) {}
