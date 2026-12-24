package vn.gotogether.auth.service.account;

import java.time.Instant;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.auth.domain.EmailNormalizer;
import vn.gotogether.auth.domain.OtpPurpose;
import vn.gotogether.auth.domain.SecurityEventType;
import vn.gotogether.auth.service.login.LoginContext;
import vn.gotogether.auth.service.login.SecurityEventLogger;
import vn.gotogether.auth.service.otp.EmailOtpSender.SentOtp;
import vn.gotogether.auth.service.otp.OtpVerificationService;
import vn.gotogether.shared.analytics.ServerEvents;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.users.api.DataExportApi;
import vn.gotogether.users.api.UserAccountApi;
import vn.gotogether.users.api.UserAccountApi.LoginAccount;

/**
 * Yêu cầu bản sao dữ liệu cá nhân từ trang công khai (ADM-24 A2). Tài khoản bị khóa hay đang chờ
 * xóa vẫn yêu cầu được, vì chỉ là xem dữ liệu của chính mình.
 */
@Service
@RequiredArgsConstructor
public class WebDataExportService {

  private final WebCodeSender codes;
  private final OtpVerificationService otpVerification;
  private final UserAccountApi users;
  private final DataExportApi exports;
  private final SecurityEventLogger securityEvents;

  @Transactional
  public SentOtp sendCode(String rawEmail, LoginContext ctx) {
    return codes.send(
        rawEmail, OtpPurpose.EXPORT_DATA, SecurityEventType.DATA_EXPORT_OTP_SENT, ctx);
  }

  /**
   * Mã đúng thì nhận yêu cầu ngay. Lần nhập sai vẫn được lưu nên không rollback.
   *
   * @return hạn đội vận hành gửi link tải
   */
  @Transactional(noRollbackFor = BusinessException.class)
  public Instant request(String rawEmail, String code, LoginContext ctx) {
    otpVerification.consume(rawEmail, OtpPurpose.EXPORT_DATA, code);
    String email = EmailNormalizer.clean(rawEmail);
    LoginAccount account =
        users
            .findByEmailNormalized(EmailNormalizer.normalize(email))
            // Tài khoản vừa bị xóa vĩnh viễn trong lúc nhập mã
            .orElseThrow(() -> new BusinessException(MsgCode.MSG_A24_03, HttpStatus.GONE));
    Instant dueAt = exports.request(account.id());
    securityEvents.log(SecurityEventType.DATA_EXPORT_REQUESTED, account.id(), email, ctx, null);
    ServerEvents.record("web_data_export_request");
    return dueAt;
  }
}
