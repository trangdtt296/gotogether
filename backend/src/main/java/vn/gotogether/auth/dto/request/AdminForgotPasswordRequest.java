package vn.gotogether.auth.dto.request;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

/** Quên mật khẩu Web admin (ADM-01 A1). */
public record AdminForgotPasswordRequest(@NotBlank @Size(max = 100) String email) {}
