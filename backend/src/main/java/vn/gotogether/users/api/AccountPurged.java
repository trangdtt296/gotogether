package vn.gotogether.users.api;

/**
 * Tài khoản hết 30 ngày chờ xóa và đang được xóa vĩnh viễn (APP-42 BR-03, BR-11; QĐ-30; KAN-21).
 * Phát đồng bộ trong giao dịch xóa: module nào giữ dữ liệu cá nhân của người dùng thì xóa / ẩn danh
 * phần của mình ngay trong listener; lỗi thì cả lần xóa quay lại để chạy lại ở lần sau.
 *
 * @param emailNormalized email cũ (để xóa nhật ký gửi mã OTP); không ghi ra log
 */
public record AccountPurged(long userId, String emailNormalized) {}
