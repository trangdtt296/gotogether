package vn.gotogether.users.service;

import java.time.Clock;
import java.time.Instant;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.users.domain.UserDevice;
import vn.gotogether.users.dto.request.RegisterDeviceRequest;
import vn.gotogether.users.repository.UserDeviceRepository;

/**
 * Lưu mã nhận thông báo đẩy của từng máy (APP-06 mục 9, APP-42). Chỉ đăng ký và gỡ mã; việc chọn
 * người nhận theo 4 công tắc làm ở module notifications khi gửi.
 */
@Service
@RequiredArgsConstructor
public class UserDeviceService {

  private final UserDeviceRepository devices;
  private final Clock clock;

  /** Thêm hoặc cập nhật máy theo (người dùng, mã thiết bị); mã FID chuyển hết về máy này. */
  @Transactional
  public void register(long userId, RegisterDeviceRequest req) {
    Instant now = Instant.now(clock);
    UserDevice d =
        devices
            .findByUserIdAndDeviceId(userId, req.deviceId())
            .orElseGet(
                () -> {
                  UserDevice created = new UserDevice();
                  created.setUserId(userId);
                  created.setDeviceId(req.deviceId());
                  created.setCreatedAt(now);
                  return created;
                });
    d.setPlatform(req.platform());
    d.setPushToken(req.pushToken());
    d.setAppVersion(req.appVersion());
    d.setLastSeenAt(now);
    UserDevice saved = devices.saveAndFlush(d);
    devices.clearTokenElsewhere(req.pushToken(), saved.getId());
  }

  /** Đăng xuất hoặc tắt thông báo: máy này không nhận push nữa. Không có máy thì bỏ qua. */
  @Transactional
  public void unregister(long userId, String deviceId) {
    devices.clearToken(userId, deviceId);
  }
}
