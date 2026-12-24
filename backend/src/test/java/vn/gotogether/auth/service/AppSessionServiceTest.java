package vn.gotogether.auth.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyLong;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.Optional;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.http.HttpStatus;
import vn.gotogether.auth.api.SessionRevokeReason;
import vn.gotogether.auth.domain.DevicePlatform;
import vn.gotogether.auth.domain.LoginMethod;
import vn.gotogether.auth.domain.UserSession;
import vn.gotogether.auth.repository.UserSessionRepository;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.shared.security.SecureTokens;
import vn.gotogether.users.api.UserAccountApi;

class AppSessionServiceTest {

  private static final Instant NOW = Instant.parse("2026-12-01T03:00:00Z");

  private final UserSessionRepository repository = mock(UserSessionRepository.class);
  private final SystemParameterApi params = mock(SystemParameterApi.class);
  private final JwtService jwt = mock(JwtService.class);
  private final Clock clock = Clock.fixed(NOW, ZoneOffset.UTC);
  private final UserAccountApi users = mock(UserAccountApi.class);
  private final AppSessionService service =
      new AppSessionService(repository, users, params, jwt, clock);

  private final DeviceInfo device =
      new DeviceInfo("dev-1", "Pixel 8", DevicePlatform.ANDROID, "10.0.0.1");

  @BeforeEach
  void setUp() {
    when(params.getInt(ParamKey.AUTH_SESSION_IDLE_DAYS)).thenReturn(90);
    when(jwt.issueAppToken(anyLong(), anyLong()))
        .thenReturn(new JwtService.AccessToken("access", NOW.plusSeconds(900)));
    when(repository.save(any()))
        .thenAnswer(
            inv -> {
              UserSession s = inv.getArgument(0);
              s.setId(11L);
              return s;
            });
  }

  private UserSession session(String refreshToken, Instant expiresAt, Instant revokedAt) {
    UserSession s = new UserSession();
    s.setId(11L);
    s.setUserId(7L);
    s.setTokenHash(SecureTokens.hash(refreshToken));
    s.setLoginMethod(LoginMethod.PASSWORD);
    s.setCreatedAt(NOW.minus(Duration.ofDays(10)));
    s.setLastUsedAt(NOW.minus(Duration.ofDays(10)));
    s.setExpiresAt(expiresAt);
    s.setRevokedAt(revokedAt);
    return s;
  }

  @Test
  void APP03_BR09_taoPhienHetHanSau90NgayKhongHoatDong() {
    IssuedSession issued = service.create(7L, LoginMethod.PASSWORD, device);

    assertThat(issued.sessionId()).isEqualTo(11L);
    assertThat(issued.accessToken()).isEqualTo("access");
    assertThat(issued.refreshToken()).hasSize(43);
    assertThat(issued.refreshTokenExpiresAt()).isEqualTo(NOW.plus(Duration.ofDays(90)));
    verify(repository)
        .save(
            org.mockito.ArgumentMatchers.argThat(
                s ->
                    s.getTokenHash().equals(SecureTokens.hash(issued.refreshToken()))
                        && s.getDeviceId().equals("dev-1")
                        && s.getPlatform() == DevicePlatform.ANDROID));
  }

  @Test
  void APP03_BR09_lamMoiThiDoiTokenVaGiaHanPhien() {
    UserSession s = session("old", NOW.plus(Duration.ofDays(1)), null);
    when(repository.lockByTokenHash(SecureTokens.hash("old"))).thenReturn(Optional.of(s));

    IssuedSession issued = service.refresh("old", "10.0.0.2");

    assertThat(issued.refreshToken()).isNotEqualTo("old");
    assertThat(s.getTokenHash()).isEqualTo(SecureTokens.hash(issued.refreshToken()));
    assertThat(s.getExpiresAt()).isEqualTo(NOW.plus(Duration.ofDays(90)));
    assertThat(s.getLastUsedAt()).isEqualTo(NOW);
    assertThat(s.getIpAddress()).isEqualTo("10.0.0.2");
  }

  @Test
  void APP03_BR09_quaHanKhongHoatDongThiMsg01_04() {
    UserSession s = session("old", NOW.minusSeconds(1), null);
    when(repository.lockByTokenHash(SecureTokens.hash("old"))).thenReturn(Optional.of(s));

    assertSessionExpired(() -> service.refresh("old", null));
  }

  @Test
  void APP50_BR06_phienDaHuyThiKhongLamMoiDuoc() {
    UserSession s = session("old", NOW.plus(Duration.ofDays(5)), NOW.minusSeconds(60));
    when(repository.lockByTokenHash(SecureTokens.hash("old"))).thenReturn(Optional.of(s));

    assertSessionExpired(() -> service.refresh("old", null));
  }

  @Test
  void refreshTokenKhongTonTaiThiMsg01_04() {
    when(repository.lockByTokenHash(any())).thenReturn(Optional.empty());

    assertSessionExpired(() -> service.refresh("khong-co", null));
  }

  @Test
  void APP42_dangXuatChiHuyPhienCuaChinhNguoiDung() {
    UserSession s = session("t", NOW.plus(Duration.ofDays(5)), null);
    when(repository.findById(11L)).thenReturn(Optional.of(s));

    service.logout(99L, 11L);
    assertThat(s.getRevokedAt()).as("phiên của người khác không bị hủy").isNull();

    service.logout(7L, 11L);
    assertThat(s.getRevokedAt()).isEqualTo(NOW);
    assertThat(s.getRevokeReason()).isEqualTo(SessionRevokeReason.LOGOUT);
  }

  @Test
  void APP50_BR06_datLaiMatKhauThiHuyMoiPhien() {
    service.revokeAll(7L, null, SessionRevokeReason.PASSWORD_RESET);
    verify(repository).revokeAll(7L, NOW, SessionRevokeReason.PASSWORD_RESET);
  }

  @Test
  void APP51_BR05_doiMatKhauThiGiuPhienHienTai() {
    service.revokeAll(7L, 11L, SessionRevokeReason.PASSWORD_CHANGED);
    verify(repository)
        .revokeAllExcept(eq(7L), eq(11L), eq(NOW), eq(SessionRevokeReason.PASSWORD_CHANGED));
  }

  @Test
  void phienConHieuLuc() {
    when(repository.findById(11L))
        .thenReturn(Optional.of(session("t", NOW.plus(Duration.ofDays(5)), null)));
    when(repository.findById(12L))
        .thenReturn(Optional.of(session("t", NOW.plus(Duration.ofDays(5)), NOW)));

    assertThat(service.isActive(11L)).isTrue();
    assertThat(service.isActive(12L)).isFalse();
    assertThat(service.isActive(13L)).isFalse();
  }

  private static void assertSessionExpired(
      org.assertj.core.api.ThrowableAssert.ThrowingCallable c) {
    assertThatThrownBy(c)
        .isInstanceOfSatisfying(
            BusinessException.class,
            e -> {
              assertThat(e.getMsgCode()).isEqualTo(MsgCode.MSG_01_04);
              assertThat(e.getStatus()).isEqualTo(HttpStatus.UNAUTHORIZED);
            });
  }
}
