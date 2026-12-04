package vn.gotogether.auth.dto.response;

/** Tên đăng nhập còn trống (APP-52 AC-02). Tên trùng / dành riêng trả lỗi MSG-52-03 / MSG-52-04. */
public record CheckUsernameResponse(String username, boolean available) {}
