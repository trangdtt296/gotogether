package vn.gotogether.auth.service.account;

import java.util.Optional;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Component;
import vn.gotogether.auth.domain.EmailFormat;
import vn.gotogether.auth.domain.EmailNormalizer;
import vn.gotogether.auth.domain.OtpPurpose;
import vn.gotogether.auth.domain.SecurityEventType;
import vn.gotogether.auth.service.login.LoginContext;
import vn.gotogether.auth.service.login.SecurityEventLogger;
import vn.gotogether.auth.service.otp.EmailOtpSender;
import vn.gotogether.auth.service.otp.EmailOtpSender.SentOtp;
import vn.gotogether.auth.service.otp.OtpSendLimitException;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.users.api.UserAccountApi;
import vn.gotogether.users.api.UserAccountApi.LoginAccount;

/** Gửi mã cho trang công khai ADM-24: không để lộ email có tài khoản hay không (E1, BR-01). */
@Component
@RequiredArgsConstructor
class WebCodeSender {

  private final UserAccountApi users;
  private final EmailOtpSender otpSender;
  private final SecurityEventLogger securityEvents;

  /** Phải gọi trong giao dịch. Email không có tài khoản vẫn trả kết quả như thường (E1). */
  SentOtp send(String rawEmail, OtpPurpose purpose, SecurityEventType event, LoginContext ctx) {
    String email = EmailNormalizer.clean(rawEmail);
    // V-01
    if (email.isEmpty()) {
      throw new BusinessException(MsgCode.MSG_48_01);
    }
    if (!EmailFormat.isValid(email)) {
      throw new BusinessException(MsgCode.MSG_48_02);
    }
    String emailNormalized = EmailNormalizer.normalize(email);
    Optional<LoginAccount> account = users.findByEmailNormalized(emailNormalized);
    try {
      SentOtp sent =
          otpSender.sendWithoutDisclosure(
              account.map(LoginAccount::email).orElse(null),
              emailNormalized,
              purpose,
              ctx.device());
      // Mục 11: nhật ký yêu cầu, lưu 90 ngày (BR-04)
      securityEvents.log(event, account.map(LoginAccount::id).orElse(null), email, ctx, null);
      return sent;
    } catch (OtpSendLimitException e) {
      // E3
      throw new BusinessException(MsgCode.MSG_04_05, HttpStatus.TOO_MANY_REQUESTS)
          .param("số phút", e.getWaitMinutes());
    }
  }
}
