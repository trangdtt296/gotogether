package vn.gotogether.auth.dto.request;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

/** Đổi refresh token lấy cặp token mới. */
public record RefreshTokenRequest(@NotBlank @Size(max = 200) String refreshToken) {}
