package vn.gotogether.auth.service.register;

import java.time.Clock;
import java.time.Instant;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.Locale;
import java.util.Optional;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.auth.domain.EmailFormat;
import vn.gotogether.auth.domain.EmailNormalizer;
import vn.gotogether.auth.domain.OtpPurpose;
import vn.gotogether.auth.service.DeviceInfo;
import vn.gotogether.auth.service.otp.EmailOtpSender;
import vn.gotogether.auth.service.otp.EmailOtpSender.Consent;
import vn.gotogether.auth.service.otp.EmailOtpSender.SentOtp;
import vn.gotogether.auth.service.otp.OtpDeliveryException;
import vn.gotogether.auth.service.otp.OtpSendLimitException;
import vn.gotogether.settings.api.LegalDocumentApi;
import vn.gotogether.settings.api.LegalDocumentApi.LegalDocumentRef;
import vn.gotogether.settings.api.LegalDocumentType;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.users.api.AccountStatus;
import vn.gotogether.users.api.UserAccountApi;
import vn.gotogether.users.api.UserAccountApi.LoginAccount;

/**
 * Đăng ký – Bước 1: xác thực email (APP-49, QĐ-42). Chỉ tạo phiên xác thực email (mã OTP mục đích
 * "đăng ký" kèm phiên bản điều khoản), không tạo tài khoản (BR-10).
 */
@Service
@RequiredArgsConstructor
public class RegisterEmailService {

  /** Ngày hiển thị trong MSG-49-13 theo giờ Việt Nam (QĐ-50). */
  private static final DateTimeFormatter DATE =
      DateTimeFormatter.ofPattern("dd/MM/yyyy").withZone(ZoneId.of("Asia/Ho_Chi_Minh"));

  private final UserAccountApi users;
  private final LegalDocumentApi legalDocuments;
  private final EmailOtpSender otpSender;
  private final Clock clock;

  /** Kết quả gửi mã: email người dùng đã nhập (để APP-04 hiển thị), hạn mã, lúc được gửi lại. */
  public record RegisterEmailResult(String email, SentOtp otp) {}

  /**
   * Luồng chính bước 5 (AC-06).
   *
   * @param rawEmail nội dung ô Email
   */
  @Transactional
  public RegisterEmailResult sendCode(
      String rawEmail, boolean acceptTerms, boolean acceptSensitiveData, DeviceInfo device) {
    // BR-03: bỏ khoảng trắng đầu, cuối và đổi chữ thường; email nhận mã là email đã nhập
    String email = rawEmail == null ? "" : rawEmail.strip().toLowerCase(Locale.ROOT);
    // V-01, E1 (kiểm tra lại ở máy chủ)
    if (email.isEmpty()) {
      throw new BusinessException(MsgCode.MSG_49_01);
    }
    // V-04, E4
    if (!EmailFormat.isValid(email)) {
      throw new BusinessException(MsgCode.MSG_49_04);
    }
    // V-12, E11, BR-09: phải tích cả 2 ô đồng ý
    if (!acceptTerms || !acceptSensitiveData) {
      throw new BusinessException(MsgCode.MSG_49_12);
    }

    // BR-03, QĐ-44: chuẩn hóa trước khi kiểm tra trùng
    String emailNormalized = EmailNormalizer.normalize(email);
    Optional<LoginAccount> existing = users.findByEmailNormalized(emailNormalized);
    if (existing.isPresent()) {
      LoginAccount account = existing.get();
      if (account.status() == AccountStatus.PENDING_DELETION) {
        // V-13, BR-12, E12: email đang trong 30 ngày chờ xóa
        BusinessException e = new BusinessException(MsgCode.MSG_49_13, HttpStatus.CONFLICT);
        if (account.deletionPurgeAfter() != null) {
          e.param("ngày xóa vĩnh viễn", DATE.format(account.deletionPurgeAfter()));
        }
        throw e;
      }
      // V-06, E5, BR-01: email đã thuộc tài khoản đang hoạt động hoặc bị khóa
      throw new BusinessException(MsgCode.MSG_49_06, HttpStatus.CONFLICT);
    }

    // BR-09, BR-10: lưu phiên bản điều khoản đang hiệu lực và thời điểm tích kèm phiên xác thực
    Instant now = Instant.now(clock);
    List<LegalDocumentRef> documents = legalDocuments.currentVersions();
    Consent consent =
        new Consent(
            versionOf(documents, LegalDocumentType.TERMS_PRIVACY),
            versionOf(documents, LegalDocumentType.SENSITIVE_DATA),
            now);

    try {
      SentOtp sent = otpSender.send(email, emailNormalized, OtpPurpose.REGISTER, consent, device);
      return new RegisterEmailResult(email, sent);
    } catch (OtpSendLimitException e) {
      // V-09, E8
      throw new BusinessException(MsgCode.MSG_49_09, HttpStatus.TOO_MANY_REQUESTS)
          .param("số phút", e.getWaitMinutes());
    } catch (OtpDeliveryException e) {
      // V-10, E9: giao dịch rollback nên lần lỗi này không tính vào giới hạn
      throw new BusinessException(MsgCode.MSG_49_11, HttpStatus.SERVICE_UNAVAILABLE);
    }
  }

  private static long versionOf(List<LegalDocumentRef> documents, LegalDocumentType type) {
    return documents.stream()
        .filter(d -> d.type() == type)
        .findFirst()
        .map(LegalDocumentRef::id)
        .orElseThrow(() -> new IllegalStateException("Chưa đăng văn bản " + type));
  }
}
