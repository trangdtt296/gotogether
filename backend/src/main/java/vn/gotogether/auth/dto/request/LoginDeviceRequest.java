package vn.gotogether.auth.dto.request;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import vn.gotogether.auth.domain.DevicePlatform;

/**
 * Thiết bị đăng nhập: dùng cho phiên theo thiết bị và ngưỡng thất bại theo thiết bị (BR-13). {@code
 * deviceId} bắt buộc để không né được ngưỡng theo thiết bị bằng cách bỏ trống (docs/ba-notes.md).
 */
public record LoginDeviceRequest(
    @NotBlank @Size(max = 100) String deviceId,
    @Size(max = 100) String deviceName,
    DevicePlatform platform) {}
