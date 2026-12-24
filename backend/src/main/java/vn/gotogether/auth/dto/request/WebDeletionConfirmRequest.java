package vn.gotogether.auth.dto.request;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

/** Xác nhận xóa tài khoản (ADM-24 AC-02). */
public record WebDeletionConfirmRequest(@NotBlank @Size(max = 200) String token) {}
