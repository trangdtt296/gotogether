package vn.gotogether.auth.service.login;

import java.time.Clock;
import java.time.Instant;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Component;
import vn.gotogether.auth.domain.AttestationStatus;
import vn.gotogether.auth.domain.SecurityEvent;
import vn.gotogether.auth.domain.SecurityEventType;
import vn.gotogether.auth.repository.SecurityEventRepository;

/**
 * Ghi {@code security_event_log} (APP-03 mục 11, BR-13). Không ghi mật khẩu, OTP, token; định danh
 * chỉ lưu dạng che một phần ({@link #mask(String)}).
 */
@Component
@RequiredArgsConstructor
public class SecurityEventLogger {

  private static final int USER_AGENT_MAX = 300;

  private final SecurityEventRepository repository;
  private final Clock clock;

  public void log(
      SecurityEventType type,
      Long userId,
      String identifier,
      LoginContext ctx,
      AttestationStatus attestation) {
    SecurityEvent e = new SecurityEvent();
    e.setEventType(type);
    e.setUserId(userId);
    e.setIdentifier(mask(identifier));
    e.setIpAddress(ctx.ipAddress());
    e.setDeviceId(ctx.deviceId());
    e.setUserAgent(truncate(ctx.userAgent()));
    e.setAttestationStatus(attestation);
    e.setOccurredAt(Instant.now(clock));
    repository.save(e);
  }

  /**
   * Che định danh: giữ 2 ký tự đầu và 2 ký tự cuối của tên đăng nhập / phần trước @, vd {@code
   * mi***hn}, {@code ba***n1@gmail.com}.
   */
  static String mask(String identifier) {
    if (identifier == null || identifier.isBlank()) {
      return null;
    }
    int at = identifier.indexOf('@');
    String local = at >= 0 ? identifier.substring(0, at) : identifier;
    String domain = at >= 0 ? identifier.substring(at) : "";
    String masked =
        local.length() <= 4
            ? local.charAt(0) + "***"
            : local.substring(0, 2) + "***" + local.substring(local.length() - 2);
    String result = masked + domain;
    return result.length() > 100 ? result.substring(0, 100) : result;
  }

  private static String truncate(String value) {
    return value == null || value.length() <= USER_AGENT_MAX
        ? value
        : value.substring(0, USER_AGENT_MAX);
  }
}
