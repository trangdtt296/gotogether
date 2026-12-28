package vn.gotogether.stamps.dto.request;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

/** Tên của hình tem đã tải lên (ADM-20). */
public record SaveStampIconRequest(
    @NotBlank(message = "Nhập tên hình.") @Size(max = 30, message = "Tên hình tối đa 30 ký tự.")
        String name) {}
