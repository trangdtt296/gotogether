package vn.gotogether.auth.service;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.auth.api.SessionRevokeReason;
import vn.gotogether.auth.domain.LoginMethod;
import vn.gotogether.auth.domain.UserSession;
import vn.gotogether.auth.repository.UserSessionRepository;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.shared.security.SecureTokens;
import vn.gotogether.users.api.AccountStatus;
import vn.gotogether.users.api.UserAccountApi;

/**
 * Phiên đăng nhập app: access token ngắn hạn (JWT) + refresh token theo thiết bị.
 *
 * <ul>
 *   <li>Tạo phiên khi đăng nhập (APP-03) hoặc hoàn tất đăng ký (APP-52).
 *   <li>Làm mới: đổi refresh token mới, gia hạn phiên thêm {@code auth.session.idle_days} ngày; quá
 *       số ngày đó không mở app thì phiên hết hạn (APP-03 BR-09, NFR-06).
 *   <li>Đăng xuất, đăng xuất mọi thiết bị (APP-50 BR-06, APP-51 BR-05).
 * </ul>
 */
@Service
@RequiredArgsConstructor
public class AppSessionService {

  private final UserSessionRepository repository;
  private final UserAccountApi users;
  private final SystemParameterApi params;
  private final JwtService jwtService;
  private final Clock clock;

  /** Tạo phiên mới cho người dùng vừa đăng nhập / đăng ký. */
  @Transactional
  public IssuedSession create(long userId, LoginMethod method, DeviceInfo device) {
    Instant now = Instant.now(clock);
    String refreshToken = SecureTokens.newToken();
    UserSession s = new UserSession();
    s.setUserId(userId);
    s.setTokenHash(SecureTokens.hash(refreshToken));
    s.setLoginMethod(method);
    s.setDeviceId(device.deviceId());
    s.setDeviceName(device.deviceName());
    s.setPlatform(device.platform());
    s.setIpAddress(device.ipAddress());
    s.setCreatedAt(now);
    s.setLastUsedAt(now);
    s.setExpiresAt(now.plus(idleTimeout()));
    repository.save(s);
    return issue(s, refreshToken);
  }

  /**
   * Đổi refresh token lấy access token mới. Token không đúng, đã dùng, phiên đã hủy hoặc hết hạn
   * thì trả MSG-01-04 (app về APP-03 với toast phiên hết hạn); phiên bị hủy vì admin khóa tài khoản
   * thì trả MSG-01-05 (ADM-16 BR-01).
   *
   * <p>Khóa dòng phiên: hai yêu cầu cùng token chạy đồng thời thì chỉ yêu cầu đầu được đổi token,
   * yêu cầu sau nhận MSG-01-04 (token cũ không còn dùng lại được). App gom các lần làm mới thành
   * một ({@code AuthInterceptor} là {@code QueuedInterceptor}).
   */
  @Transactional
  public IssuedSession refresh(String refreshToken, String ipAddress) {
    Instant now = Instant.now(clock);
    UserSession s =
        repository.lockByTokenHash(SecureTokens.hash(refreshToken)).orElseThrow(this::expired);
    if (!s.isActive(now)) {
      throw lockedByAdmin(s)
          ? new BusinessException(MsgCode.MSG_01_05, HttpStatus.FORBIDDEN)
          : expired();
    }
    // APP-03 BR-09: mỗi lần dùng app thì tính lại 90 ngày không hoạt động
    String newToken = SecureTokens.newToken();
    s.setTokenHash(SecureTokens.hash(newToken));
    s.setLastUsedAt(now);
    s.setExpiresAt(now.plus(idleTimeout()));
    if (ipAddress != null) {
      s.setIpAddress(ipAddress);
    }
    return issue(s, newToken);
  }

  /**
   * Cấp lại phiên cho thiết bị hiện tại sau khi đổi mật khẩu (BR-05 của APP-51): đổi refresh token
   * tại chỗ, refresh token cũ của thiết bị này không dùng được nữa.
   */
  @Transactional
  public IssuedSession reissue(long userId, long sessionId) {
    Instant now = Instant.now(clock);
    UserSession s =
        repository
            .findById(sessionId)
            .filter(x -> x.getUserId() == userId && x.isActive(now))
            .orElseThrow(this::expired);
    String newToken = SecureTokens.newToken();
    s.setTokenHash(SecureTokens.hash(newToken));
    s.setLastUsedAt(now);
    s.setExpiresAt(now.plus(idleTimeout()));
    return issue(s, newToken);
  }

  /** Đăng xuất thiết bị hiện tại (APP-42). Phiên đã hủy thì bỏ qua. */
  @Transactional
  public void logout(long userId, long sessionId) {
    repository
        .findById(sessionId)
        .filter(s -> s.getUserId() == userId)
        .ifPresent(s -> s.revoke(Instant.now(clock), SessionRevokeReason.LOGOUT));
  }

  /**
   * Hủy mọi phiên của người dùng, trừ {@code keepSessionId} nếu khác null.
   *
   * @return số phiên bị hủy
   */
  @Transactional
  public int revokeAll(long userId, Long keepSessionId, SessionRevokeReason reason) {
    Instant now = Instant.now(clock);
    return keepSessionId == null
        ? repository.revokeAll(userId, now, reason)
        : repository.revokeAllExcept(userId, keepSessionId, now, reason);
  }

  /** Phiên còn hiệu lực không (dùng khi kiểm tra access token). */
  @Transactional(readOnly = true)
  public boolean isActive(long sessionId) {
    Instant now = Instant.now(clock);
    return repository.findById(sessionId).map(s -> s.isActive(now)).orElse(false);
  }

  /** ADM-16 AT-02: phiên bị hủy vì admin khóa và tài khoản vẫn đang khóa. */
  private boolean lockedByAdmin(UserSession s) {
    return s.getRevokeReason() == SessionRevokeReason.ACCOUNT_LOCKED
        && users.findProfile(s.getUserId()).stream()
            .anyMatch(u -> u.status() == AccountStatus.LOCKED);
  }

  private IssuedSession issue(UserSession s, String refreshToken) {
    JwtService.AccessToken access = jwtService.issueAppToken(s.getUserId(), s.getId());
    return new IssuedSession(
        s.getId(), access.value(), access.expiresAt(), refreshToken, s.getExpiresAt());
  }

  private Duration idleTimeout() {
    return Duration.ofDays(params.getInt(ParamKey.AUTH_SESSION_IDLE_DAYS));
  }

  private BusinessException expired() {
    return new BusinessException(MsgCode.MSG_01_04, HttpStatus.UNAUTHORIZED);
  }
}
