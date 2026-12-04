package vn.gotogether.auth.dto.request;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

/**
 * Mã xác thực 2 bước (ADM-01 luồng chính bước 4, A2).
 *
 * @param challengeToken vé nhận được ở bước nhập mật khẩu
 * @param code mã 6 số từ ứng dụng xác thực
 */
public record AdminTotpRequest(
    @NotBlank @Size(max = 2048) String challengeToken, @Size(max = 10) String code) {}
