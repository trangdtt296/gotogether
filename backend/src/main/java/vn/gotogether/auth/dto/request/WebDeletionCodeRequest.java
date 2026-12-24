package vn.gotogether.auth.dto.request;

import jakarta.validation.constraints.Size;

/** Gửi mã xác nhận xóa tài khoản (ADM-24 AC-01). Email kiểm tra ở service để trả đúng MSG. */
public record WebDeletionCodeRequest(@Size(max = 254) String email) {}
