package vn.gotogether.auth.service.login;

import vn.gotogether.auth.service.DeviceInfo;

/**
 * Thông tin kèm mỗi yêu cầu đăng nhập: thiết bị, IP, trình duyệt / app và mã xác thực ứng dụng (App
 * Attest / Play Integrity, BR-13 của APP-03).
 */
public record LoginContext(DeviceInfo device, String userAgent, String attestationToken) {

  public String ipAddress() {
    return device.ipAddress();
  }

  public String deviceId() {
    return device.deviceId();
  }
}
