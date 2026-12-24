package vn.gotogether.auth.service.otp;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.Optional;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.auth.domain.EmailFormat;
import vn.gotogether.auth.domain.EmailNormalizer;
import vn.gotogether.auth.domain.EmailOtp;
import vn.gotogether.auth.domain.OtpPurpose;
import vn.gotogether.auth.domain.VerificationSession;
import vn.gotogether.auth.repository.EmailOtpRepository;
import vn.gotogether.auth.repository.VerificationSessionRepository;
import vn.gotogether.auth.service.DeviceInfo;
import vn.gotogether.auth.service.otp.EmailOtpSender.Consent;
import vn.gotogether.auth.service.otp.EmailOtpSender.SentOtp;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.shared.error.ApiException;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.ErrorCode;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.shared.security.SecureTokens;
import vn.gotogether.users.api.AccountStatus;
import vn.gotogether.users.api.UserAccountApi;
import vn.gotogether.users.api.UserAccountApi.LoginAccount;

/**
 * APP-04 Nhập mã OTP: kiểm tra mã (luồng chính bước 3–6) và gửi lại mã (A1), dùng chung cho luồng 1
 * (đăng ký, QĐ-42) và luồng 2 (đặt lại mật khẩu).
 */
@Service
@RequiredArgsConstructor
public class OtpVerificationService {

  private final EmailOtpRepository otps;
  private final VerificationSessionRepository sessions;
  private final EmailOtpSender otpSender;
  private final UserAccountApi users;
  private final SystemParameterApi params;
  private final PasswordEncoder passwordEncoder;
  private final Clock clock;

  /** Phiên vừa cấp: token gốc chỉ trả cho app 1 lần. */
  public record IssuedVerification(OtpPurpose purpose, String token, Instant expiresAt) {}

  /**
   * Kiểm tra mã (V-02, V-03, V-04, V-07). Lần nhập sai vẫn được lưu dù trả lỗi, nên giao dịch không
   * rollback khi ném {@link BusinessException}.
   */
  @Transactional(noRollbackFor = BusinessException.class)
  public IssuedVerification verify(String rawEmail, OtpPurpose purpose, String code) {
    String email = cleanEmail(rawEmail);
    String emailNormalized = EmailNormalizer.normalize(email);
    Instant now = Instant.now(clock);
    EmailOtp otp = check(emailNormalized, purpose, code, now);

    VerificationSession session = new VerificationSession();
    if (purpose == OtpPurpose.RESET_PASSWORD) {
      // V-07, E6: mã đúng nhưng tài khoản bị Admin khóa → MSG-01-05; mã bị hủy
      LoginAccount account = resetAccount(emailNormalized, now, otp);
      session.setUserId(account.id());
    } else {
      // BR-12: phiên đăng ký mang theo đồng ý điều khoản đã tích ở APP-49 (BR-09, BR-10)
      session.setTermsVersionId(otp.getTermsVersionId());
      session.setSensitiveVersionId(otp.getSensitiveVersionId());
      session.setConsentedAt(otp.getConsentedAt());
    }
    otp.setVerifiedAt(now);

    // BR-07 (luồng 2, 10 phút) / BR-12 (luồng 1, 30 phút): phiên dùng 1 lần
    int minutes =
        params.getInt(
            purpose == OtpPurpose.REGISTER
                ? ParamKey.AUTH_REGISTER_SESSION_MINUTES
                : ParamKey.AUTH_RESET_SESSION_MINUTES);
    String token = SecureTokens.newToken();
    session.setTokenHash(SecureTokens.hash(token));
    session.setPurpose(purpose);
    session.setEmail(email);
    session.setEmailNormalized(emailNormalized);
    session.setOtpId(otp.getId());
    session.setCreatedAt(now);
    session.setExpiresAt(now.plus(Duration.ofMinutes(minutes)));
    sessions.save(session);
    return new IssuedVerification(purpose, token, session.getExpiresAt());
  }

  /**
   * Kiểm tra mã và đánh dấu đã dùng mà không cấp phiên xác thực: dùng khi xác thực lại ngay trong 1
   * thao tác (xóa tài khoản, BR-10 của APP-42). Lần nhập sai vẫn được lưu nên nơi gọi không được
   * rollback khi gặp {@link BusinessException}.
   */
  public void consume(String rawEmail, OtpPurpose purpose, String code) {
    String emailNormalized = EmailNormalizer.normalize(cleanEmail(rawEmail));
    Instant now = Instant.now(clock);
    check(emailNormalized, purpose, code, now).setVerifiedAt(now);
  }

  /** Kiểm tra mã gần nhất của email và mục đích (V-02, V-03, V-04 của APP-04). */
  private EmailOtp check(String emailNormalized, OtpPurpose purpose, String code, Instant now) {
    int maxAttempts = params.getInt(ParamKey.AUTH_OTP_MAX_ATTEMPTS);
    // BR-01: mã gắn với email và mục đích; chỉ mã gửi gần nhất còn hiệu lực (BR-02)
    EmailOtp otp =
        otps.findFirstByEmailNormalizedAndPurposeOrderBySentAtDescIdDesc(emailNormalized, purpose)
            .orElseThrow(OtpVerificationService::expired);
    if (otp.getVerifiedAt() != null) {
      // Mã đã dùng không dùng lại được (mục 2, kết quả sau khi hoàn thành)
      throw expired();
    }
    if (otp.getInvalidatedAt() != null) {
      // V-03, E2: mã đã bị hủy vì sai quá số lần
      if (otp.getFailedAttempts() >= maxAttempts) {
        throw tooManyAttempts(maxAttempts);
      }
      throw expired();
    }
    // V-04, E3, AT-03: quá thời hạn thì báo hết hạn, kể cả khi mã đúng
    if (now.isAfter(otp.getExpiresAt())) {
      throw expired();
    }
    // V-02, E1
    if (code == null
        || !code.matches("\\d{6}")
        || !passwordEncoder.matches(code, otp.getCodeHash())) {
      int failed = otp.getFailedAttempts() + 1;
      otp.setFailedAttempts(failed);
      if (failed >= maxAttempts) {
        // BR-04, V-03, AT-02: sai lần thứ {số lần tối đa} thì mã bị hủy
        otp.setInvalidatedAt(now);
        throw tooManyAttempts(maxAttempts);
      }
      throw new BusinessException(MsgCode.MSG_04_01).param("n", maxAttempts - failed);
    }
    return otp;
  }

  /**
   * A1, AC-04: gửi mã mới tới cùng email, cùng mục đích; mã cũ hết hiệu lực (BR-02). Tính vào giới
   * hạn BR-03 (V-05 → MSG-04-05); dịch vụ email lỗi thì MSG-04-09 và không tính (E7).
   */
  @Transactional
  public SentOtp resend(String rawEmail, OtpPurpose purpose, DeviceInfo device) {
    String email = cleanEmail(rawEmail);
    String emailNormalized = EmailNormalizer.normalize(email);
    Consent consent = null;
    if (purpose == OtpPurpose.REGISTER) {
      // Luồng 1: mã mới giữ đồng ý điều khoản đã tích ở APP-49 (BR-09, BR-10 của APP-49)
      EmailOtp previous =
          otps.findTopByEmailNormalizedAndPurposeOrderBySentAtDescIdDesc(emailNormalized, purpose)
              .filter(o -> o.getTermsVersionId() != null && o.getSensitiveVersionId() != null)
              .orElseThrow(
                  () -> new ApiException(ErrorCode.CONFLICT, "Chưa gửi mã đăng ký ở APP-49"));
      consent =
          new Consent(
              previous.getTermsVersionId(),
              previous.getSensitiveVersionId(),
              previous.getConsentedAt());
    } else {
      // Luồng 2: chỉ gửi cho tài khoản còn tồn tại, không bị khóa (V-03, V-04 của APP-48)
      resetAccount(emailNormalized, Instant.now(clock), null);
    }

    try {
      return otpSender.send(email, emailNormalized, purpose, consent, device);
    } catch (OtpSendLimitException e) {
      // V-05, E4, AT-01
      throw new BusinessException(MsgCode.MSG_04_05, HttpStatus.TOO_MANY_REQUESTS)
          .param("số phút", e.getWaitMinutes());
    } catch (OtpDeliveryException e) {
      // E7: giao dịch rollback nên lần lỗi này không tính vào giới hạn
      throw new BusinessException(MsgCode.MSG_04_09, HttpStatus.SERVICE_UNAVAILABLE);
    }
  }

  /**
   * Tài khoản của luồng 2. Tài khoản bị khóa (V-07) → MSG-01-05 và hủy mã [otp] (nếu có); không còn
   * tài khoản → MSG-48-03.
   */
  private LoginAccount resetAccount(String emailNormalized, Instant now, EmailOtp otp) {
    Optional<LoginAccount> account =
        users
            .findByEmailNormalized(emailNormalized)
            .filter(a -> a.status() != AccountStatus.DELETED);
    if (account.isEmpty()) {
      if (otp != null) otp.setInvalidatedAt(now);
      throw new BusinessException(MsgCode.MSG_48_03);
    }
    if (account.get().status() == AccountStatus.LOCKED) {
      if (otp != null) otp.setInvalidatedAt(now);
      throw new BusinessException(MsgCode.MSG_01_05, HttpStatus.FORBIDDEN);
    }
    return account.get();
  }

  private static String cleanEmail(String rawEmail) {
    String email = EmailNormalizer.clean(rawEmail);
    if (!EmailFormat.isValid(email)) {
      // Email đến từ màn trước (APP-49 / APP-48) nên không có MSG riêng ở APP-04
      throw new ApiException(ErrorCode.VALIDATION, "Email không hợp lệ.");
    }
    return email;
  }

  private static BusinessException expired() {
    return new BusinessException(MsgCode.MSG_04_03, HttpStatus.GONE);
  }

  private static BusinessException tooManyAttempts(int maxAttempts) {
    return new BusinessException(MsgCode.MSG_04_02, HttpStatus.GONE)
        .param("số lần tối đa", maxAttempts);
  }
}
