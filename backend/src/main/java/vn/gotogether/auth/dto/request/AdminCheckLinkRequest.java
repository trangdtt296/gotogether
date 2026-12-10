package vn.gotogether.auth.dto.request;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

/**
 * Kiểm tra link đặt mật khẩu khi mở trang (ADM-01 A1, A2).
 *
 * @param token mã trong link
 */
public record AdminCheckLinkRequest(@NotBlank @Size(max = 200) String token) {}
