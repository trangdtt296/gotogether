package vn.gotogether.auth.service.login;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Component;
import vn.gotogether.auth.domain.AttestationStatus;
import vn.gotogether.auth.domain.SecurityEventType;
import vn.gotogether.auth.repository.SecurityEventRepository;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.MsgCode;

/**
 * Chống dò mật khẩu theo IP và theo thiết bị (BR-13 của APP-03, QĐ-47).
 *
 * <p>Đếm số lần đăng nhập thất bại trong cửa sổ {@code auth.ip.window_minutes}. Nhiều người dùng
 * chung một IP (wifi, 4G) nên ngưỡng theo IP ({@code auth.ip.max_failures}) cao hơn ngưỡng theo
 * thiết bị ({@code auth.device.max_failures}); thiết bị không tạo được mã xác thực ứng dụng dùng
 * {@code auth.unattested.max_failures}, chỉ tính cho chính thiết bị đó. Áp giống nhau cho định danh
 * có thật và không tồn tại (BR-04), nên kẻ dò không phân biệt được bằng tốc độ bị chặn.
 */
@Component
@RequiredArgsConstructor
class LoginThrottle {

  private final SecurityEventRepository events;
  private final SystemParameterApi params;
  private final AppAttestationVerifier attestationVerifier;
  private final SecurityEventLogger logger;
  private final Clock clock;

  /**
   * Kiểm tra mã xác thực ứng dụng (V-10). Mã không hợp lệ thì từ chối với MSG-03-11.
   *
   * @return trạng thái xác thực để ghi nhật ký và chọn ngưỡng
   */
  AttestationStatus checkAttestation(LoginContext ctx, String identifier) {
    AttestationStatus status =
        attestationVerifier.verify(ctx.attestationToken(), ctx.device().platform());
    if (status == AttestationStatus.INVALID) {
      // E9, BR-13: máy root / jailbreak, máy ảo, app bị sửa
      logger.log(SecurityEventType.LOGIN_ATTESTATION_REJECTED, null, identifier, ctx, status);
      throw new BusinessException(MsgCode.MSG_03_11, HttpStatus.FORBIDDEN);
    }
    return status;
  }

  /** V-07: IP / thiết bị chưa vượt ngưỡng thất bại, nếu vượt thì MSG-03-10. */
  void checkNotThrottled(LoginContext ctx, String identifier, AttestationStatus attestation) {
    Instant now = Instant.now(clock);
    Duration window = Duration.ofMinutes(params.getInt(ParamKey.AUTH_IP_WINDOW_MINUTES));
    Instant since = now.minus(window);
    int maxByIp = params.getInt(ParamKey.AUTH_IP_MAX_FAILURES);
    int maxByDevice =
        params.getInt(
            attestation == AttestationStatus.VALID
                ? ParamKey.AUTH_DEVICE_MAX_FAILURES
                : ParamKey.AUTH_UNATTESTED_MAX_FAILURES);

    long byIp =
        ctx.ipAddress() == null
            ? 0
            : events.countByIp(ctx.ipAddress(), SecurityEventType.COUNTED_FAILURES, since);
    long byDevice =
        ctx.deviceId() == null
            ? 0
            : events.countByDevice(ctx.deviceId(), SecurityEventType.COUNTED_FAILURES, since);
    if (byIp < maxByIp && byDevice < maxByDevice) {
      return;
    }
    var types = SecurityEventType.COUNTED_FAILURES;
    Instant oldest =
        (byIp >= maxByIp
                ? events.oldestByIp(ctx.ipAddress(), types, since)
                : events.oldestByDevice(ctx.deviceId(), types, since))
            .orElse(now);
    logger.log(SecurityEventType.LOGIN_THROTTLED, null, identifier, ctx, attestation);
    throw new BusinessException(MsgCode.MSG_03_10, HttpStatus.TOO_MANY_REQUESTS)
        .param("số phút", minutesUntil(oldest.plus(window), now));
  }

  /** Số phút còn lại, làm tròn lên, tối thiểu 1. */
  static long minutesUntil(Instant until, Instant now) {
    long seconds = Math.max(0, Duration.between(now, until).toSeconds());
    return Math.max(1, (seconds + 59) / 60);
  }
}
