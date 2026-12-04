package vn.gotogether.auth.service.register;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.List;
import java.util.Objects;
import java.util.stream.Stream;
import lombok.RequiredArgsConstructor;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.auth.domain.LoginMethod;
import vn.gotogether.auth.domain.OtpPurpose;
import vn.gotogether.auth.domain.PasswordPolicy;
import vn.gotogether.auth.domain.SecurityEvent;
import vn.gotogether.auth.domain.SecurityEventType;
import vn.gotogether.auth.domain.UsernamePolicy;
import vn.gotogether.auth.domain.VerificationSession;
import vn.gotogether.auth.repository.SecurityEventRepository;
import vn.gotogether.auth.repository.VerificationSessionRepository;
import vn.gotogether.auth.service.AppSessionService;
import vn.gotogether.auth.service.DeviceInfo;
import vn.gotogether.auth.service.IssuedSession;
import vn.gotogether.auth.service.SecureTokens;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.users.api.UserAccountApi;
import vn.gotogether.users.api.UserAccountApi.LoginAccount;
import vn.gotogether.users.api.UserAccountApi.NewEmailAccount;
import vn.gotogether.users.api.UserAccountApi.UsernameAvailability;

/**
 * Đăng ký – Bước 2: tạo tên đăng nhập và mật khẩu (APP-52, QĐ-42). Tài khoản chỉ được tạo khi hoàn
 * tất thành công (BR-07); mọi kiểm tra làm lại ở máy chủ dù app đã kiểm tra.
 */
@Service
@RequiredArgsConstructor
public class RegisterAccountService {

  /** Số gợi ý tên kèm MSG-52-03 (A1). */
  private static final int SUGGESTION_COUNT = 2;

  private static final Duration CHECK_WINDOW = Duration.ofMinutes(1);

  /** Tên chỗ trống trong nội dung MSG-52-01 (msg-catalog). */
  private static final String MSG_52_01_FIELD = "tên đăng nhập / mật khẩu / xác nhận mật khẩu";

  private final UserAccountApi users;
  private final VerificationSessionRepository sessions;
  private final SecurityEventRepository events;
  private final AppSessionService appSessions;
  private final SystemParameterApi params;
  private final PasswordEncoder passwordEncoder;
  private final Clock clock;

  /** Tài khoản vừa tạo kèm phiên đăng nhập (luồng chính bước 6, 7). */
  public record RegisteredAccount(LoginAccount account, IssuedSession session) {}

  /**
   * Báo sớm tên đăng nhập còn trống (AC-02, BR-06). Lần kiểm tra vượt giới hạn thì báo MSG-52-07
   * (V-08); máy chủ vẫn kiểm tra khi hoàn tất. Lần kiểm tra được ghi lại dù trả lỗi để đếm giới
   * hạn, nên giao dịch không rollback khi ném {@link BusinessException}.
   */
  @Transactional(noRollbackFor = BusinessException.class)
  public void checkUsername(String rawUsername, DeviceInfo device) {
    String username = rawUsername == null ? "" : rawUsername;
    // V-02, E2
    if (!UsernamePolicy.isValid(username)) {
      throw new BusinessException(MsgCode.MSG_52_02);
    }
    throttleCheck(device);
    assertAvailable(username);
  }

  /**
   * Hoàn tất đăng ký (AC-05, luồng chính bước 6). Mọi lỗi kiểm tra ném {@link BusinessException}
   * trước khi ghi gì, nên không có tài khoản nào được tạo (BR-07).
   */
  @Transactional
  public RegisteredAccount complete(
      String verificationToken, String rawUsername, String password, DeviceInfo device) {
    // V-01, E1 (kiểm tra lại ở máy chủ)
    if (rawUsername == null || rawUsername.isEmpty()) {
      throw new BusinessException(MsgCode.MSG_52_01).param(MSG_52_01_FIELD, "tên đăng nhập");
    }
    if (password == null || password.isEmpty()) {
      throw new BusinessException(MsgCode.MSG_52_01).param(MSG_52_01_FIELD, "mật khẩu");
    }

    Instant now = Instant.now(clock);
    // V-06, E7, AT-01: phiên còn hiệu lực (30 phút từ lúc xác thực email), chưa dùng (BR-12 của
    // APP-04). Khóa dòng để hai lần bấm cùng lúc chỉ một lần được xử lý (BR-09).
    VerificationSession session =
        sessions
            .lockByTokenHash(SecureTokens.hash(verificationToken))
            .filter(s -> s.getPurpose() == OtpPurpose.REGISTER)
            .filter(s -> s.getConsumedAt() == null && now.isBefore(s.getExpiresAt()))
            .orElseThrow(() -> new BusinessException(MsgCode.MSG_52_09, HttpStatus.GONE));

    // V-07, E8: email vừa được dùng cho tài khoản khác (Google / Apple) khi người dùng ở APP-52
    if (users.findByEmailNormalized(session.getEmailNormalized()).isPresent()) {
      throw new BusinessException(MsgCode.MSG_49_06, HttpStatus.CONFLICT);
    }
    // V-02, E2
    if (!UsernamePolicy.isValid(rawUsername)) {
      throw new BusinessException(MsgCode.MSG_52_02);
    }
    // V-04, E4: mật khẩu theo BR-04 (QĐ-70)
    if (!PasswordPolicy.isValid(password)) {
      throw new BusinessException(MsgCode.MSG_52_05);
    }
    // V-03, E3: tên chưa có người dùng, không phải tên dành riêng
    assertAvailable(rawUsername);

    LoginAccount account;
    try {
      account =
          users.createEmailAccount(
              new NewEmailAccount(
                  rawUsername,
                  session.getEmail(),
                  session.getEmailNormalized(),
                  // BR-08: băm ngay ở máy chủ, không lưu hay ghi log mật khẩu gốc
                  passwordEncoder.encode(password),
                  consentDocumentIds(session),
                  session.getConsentedAt() == null ? now : session.getConsentedAt(),
                  device.ipAddress()));
    } catch (DataIntegrityViolationException e) {
      // Người khác vừa lấy tên / email giữa lúc kiểm tra và lúc tạo (ràng buộc duy nhất)
      if (String.valueOf(e.getMostSpecificCause().getMessage()).contains("email_normalized")) {
        throw new BusinessException(MsgCode.MSG_49_06, HttpStatus.CONFLICT);
      }
      throw new BusinessException(MsgCode.MSG_52_03, HttpStatus.CONFLICT)
          .param("gợi ý 1", "")
          .param("gợi ý 2", "");
    }

    // Mục 2: phiên đăng ký bị hủy sau khi tạo tài khoản
    session.setConsumedAt(now);
    // Luồng chính bước 6: trả phiên đăng nhập để app vào APP-05
    IssuedSession issued = appSessions.create(account.id(), LoginMethod.REGISTER, device);
    return new RegisteredAccount(account, issued);
  }

  /**
   * A2: người dùng chọn "Thoát" thì hủy phiên đăng ký, không có tài khoản nào được tạo. Phiên không
   * có, hết hạn hoặc đã dùng thì bỏ qua (xóa phiên là việc nên làm, không phải lỗi).
   */
  @Transactional
  public void cancel(String verificationToken) {
    sessions
        .lockByTokenHash(SecureTokens.hash(verificationToken))
        .filter(s -> s.getPurpose() == OtpPurpose.REGISTER && s.getConsumedAt() == null)
        .ifPresent(s -> s.setConsumedAt(Instant.now(clock)));
  }

  /** V-03: tên đã có người dùng (kèm gợi ý, E3.1) hoặc dành riêng (E3.2). */
  private void assertAvailable(String username) {
    UsernameAvailability availability = users.checkUsername(username);
    if (availability == UsernameAvailability.RESERVED) {
      throw new BusinessException(MsgCode.MSG_52_04, HttpStatus.CONFLICT);
    }
    if (availability == UsernameAvailability.TAKEN) {
      List<String> suggestions = users.suggestUsernames(username, SUGGESTION_COUNT);
      BusinessException e = new BusinessException(MsgCode.MSG_52_03, HttpStatus.CONFLICT);
      for (int i = 0; i < SUGGESTION_COUNT; i++) {
        e.param("gợi ý " + (i + 1), i < suggestions.size() ? suggestions.get(i) : "");
      }
      throw e;
    }
  }

  /**
   * BR-06, V-08, E6: tối đa {@code auth.username_check.per_minute} lần mỗi phút mỗi thiết bị (không
   * có mã thiết bị thì tính theo IP) để chặn dò danh sách tên đăng nhập.
   */
  private void throttleCheck(DeviceInfo device) {
    Instant now = Instant.now(clock);
    Instant since = now.minus(CHECK_WINDOW);
    List<SecurityEventType> types = List.of(SecurityEventType.USERNAME_CHECK);
    long used =
        device.deviceId() != null
            ? events.countByDevice(device.deviceId(), types, since)
            : events.countByIp(device.ipAddress(), types, since);
    if (used >= params.getInt(ParamKey.AUTH_USERNAME_CHECK_PER_MINUTE)) {
      throw new BusinessException(MsgCode.MSG_52_07, HttpStatus.TOO_MANY_REQUESTS);
    }
    SecurityEvent e = new SecurityEvent();
    e.setEventType(SecurityEventType.USERNAME_CHECK);
    e.setIpAddress(device.ipAddress());
    e.setDeviceId(device.deviceId());
    e.setOccurredAt(now);
    events.save(e);
  }

  /** BR-10 của APP-03: phiên bản điều khoản đã tích ở APP-49, chép từ phiên đăng ký. */
  private static List<Long> consentDocumentIds(VerificationSession session) {
    return Stream.of(session.getTermsVersionId(), session.getSensitiveVersionId())
        .filter(Objects::nonNull)
        .toList();
  }
}
