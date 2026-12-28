package vn.gotogether.stamps.dto.request;

import jakarta.validation.constraints.NotNull;

/** Bật hoặc tắt một mẫu poster, hình tem (ADM-20). */
public record EnabledRequest(@NotNull Boolean enabled) {}
