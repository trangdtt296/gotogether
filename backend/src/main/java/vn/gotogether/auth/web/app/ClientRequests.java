package vn.gotogether.auth.web.app;

import jakarta.servlet.http.HttpServletRequest;
import vn.gotogether.auth.dto.request.LoginDeviceRequest;
import vn.gotogether.auth.service.DeviceInfo;

/**
 * Một chỗ duy nhất đọc thông tin client từ request cho các API đăng nhập / đăng ký.
 *
 * <p>IP lấy bằng {@link HttpServletRequest#getRemoteAddr()}: khi chạy sau reverse proxy, Tomcat đã
 * thay giá trị này bằng IP thật trong {@code X-Forwarded-For} ({@code
 * server.forward-headers-strategy=native}, chỉ tin proxy trong danh sách). Không tự đọc header
 * {@code X-Forwarded-For} ở đây vì client giả mạo được.
 */
final class ClientRequests {

  private ClientRequests() {}

  static String ipAddress(HttpServletRequest request) {
    return request.getRemoteAddr();
  }

  /** {@code device} rỗng (thao tác không gửi thân yêu cầu) thì chỉ còn IP. */
  static DeviceInfo device(LoginDeviceRequest device, HttpServletRequest request) {
    if (device == null) {
      return new DeviceInfo(null, null, null, ipAddress(request));
    }
    return new DeviceInfo(
        device.deviceId(), device.deviceName(), device.platform(), ipAddress(request));
  }
}
