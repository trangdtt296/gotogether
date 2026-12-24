package vn.gotogether.auth.dto.request;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

/** Kiểm tra mã xác nhận xóa tài khoản (ADM-24 luồng chính bước 3). */
public record WebDeletionVerifyRequest(
    @NotNull @Size(max = 254) String email, @NotNull @Size(max = 10) String code) {}
