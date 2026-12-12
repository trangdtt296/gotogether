package vn.gotogether.users.dto.request;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import vn.gotogether.users.domain.UserDevice;

/**
 * App báo mã nhận thông báo đẩy của máy này (APP-42, APP-06).
 *
 * @param deviceId mã thiết bị app tự tạo, cùng giá trị gửi lúc đăng nhập
 * @param pushToken Firebase Installation ID (FID)
 */
public record RegisterDeviceRequest(
    @NotBlank @Size(max = 100) String deviceId,
    @NotNull UserDevice.Platform platform,
    @NotBlank @Size(max = 500) String pushToken,
    @Size(max = 20) String appVersion) {}
