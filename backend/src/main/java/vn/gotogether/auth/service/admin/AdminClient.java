package vn.gotogether.auth.service.admin;

/** Thông tin trình duyệt gửi yêu cầu (nhật ký đăng nhập ADM-01 mục 11). */
public record AdminClient(String ipAddress, String userAgent) {}
