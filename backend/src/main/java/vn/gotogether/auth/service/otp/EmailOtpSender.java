package vn.gotogether.auth.service.otp;

import java.security.SecureRandom;
import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.Optional;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import vn.gotogether.auth.domain.EmailOtp;
import vn.gotogether.auth.domain.OtpPurpose;
import vn.gotogether.auth.repository.EmailOtpRepository;
import vn.gotogether.auth.service.DeviceInfo;
import vn.gotogether.auth.service.otp.OtpMailListener.OtpMail;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.shared.mail.AppMailSender;

/**
 * Gửi mã OTP 6 số tới email, dùng chung cho APP-49, APP-48 và "Gửi lại mã" ở APP-04.
 *
 * <ul>
 *   <li>BR-01 của APP-04: mã 6 chữ số, hiệu lực {@code auth.otp.ttl_minutes}, gắn email và mục
 *       đích; chỉ lưu mã đã băm.
 *   <li>BR-02 của APP-04: mã mới làm mã cũ cùng mục đích hết hiệu lực.
 *   <li>BR-03 của APP-04: tối đa {@code auth.otp.send_limit} lần gửi thành công mỗi email trong
 *       {@code auth.otp.send_window_minutes} phút gần nhất, tính chung mọi mục đích.
 *   <li>Lần gửi lỗi do dịch vụ email không tính vào giới hạn: gọi trong giao dịch, lỗi thì ném
 *       {@link OtpDeliveryException} để giao dịch rollback dòng vừa thêm.
 * </ul>
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class EmailOtpSender {

  private static final SecureRandom RANDOM = new SecureRandom();

  private final EmailOtpRepository otps;
  private final SystemParameterApi params;
  private final PasswordEncoder passwordEncoder;
  private final AppMailSender mailSender;
  private final ApplicationEventPublisher publisher;
  private final Clock clock;

  /** Đồng ý điều khoản đi kèm mã đăng ký (BR-09, BR-10 của APP-49). */
  public record Consent(long termsVersionId, long sensitiveVersionId, Instant consentedAt) {}

  /**
   * Kết quả gửi mã: lúc gửi, thời điểm mã hết hạn và lúc được gửi lại (BR-01, BR-02 của APP-04).
   */
  public record SentOtp(Instant sentAt, Instant expiresAt, Instant resendAvailableAt) {}

  /**
   * Kiểm tra giới hạn gửi mã (V-09 của APP-49, V-05 của APP-04) mà không gửi.
   *
   * <p>Ba ngưỡng trong cùng cửa sổ {@code auth.otp.send_window_minutes}: theo email ({@code
   * auth.otp.send_limit}), theo IP ({@code auth.otp.ip_send_limit}) và theo thiết bị ({@code
   * auth.otp.device_send_limit}) (BR-03 của APP-04, QĐ-73). Vượt ngưỡng nào cũng báo cùng một MSG.
   *
   * @throws OtpSendLimitException khi vượt một trong các ngưỡng
   */
  public void checkSendLimit(String emailNormalized, DeviceInfo device) {
    Instant now = Instant.now(clock);
    Duration window = Duration.ofMinutes(params.getInt(ParamKey.AUTH_OTP_SEND_WINDOW_MINUTES));
    Instant since = now.minus(window);

    Optional<Instant> oldest = Optional.empty();
    if (otps.countSentSince(emailNormalized, since)
        >= params.getInt(ParamKey.AUTH_OTP_SEND_LIMIT)) {
      oldest = otps.oldestSentSince(emailNormalized, since);
    } else if (device != null
        && device.ipAddress() != null
        && otps.countSentByIpSince(device.ipAddress(), since)
            >= params.getInt(ParamKey.AUTH_OTP_IP_SEND_LIMIT)) {
      oldest = otps.oldestSentByIpSince(device.ipAddress(), since);
    } else if (device != null
        && device.deviceId() != null
        && otps.countSentByDeviceSince(device.deviceId(), since)
            >= params.getInt(ParamKey.AUTH_OTP_DEVICE_SEND_LIMIT)) {
      oldest = otps.oldestSentByDeviceSince(device.deviceId(), since);
    } else {
      return;
    }
    throw new OtpSendLimitException(minutesUntil(oldest.orElse(now).plus(window), now));
  }

  /**
   * Tạo mã, hủy mã cũ cùng mục đích và gửi email. Phải gọi trong giao dịch của nơi dùng.
   *
   * @param email email người dùng đã nhập (nhận mã)
   * @param emailNormalized email chuẩn hóa (QĐ-44), dùng đếm giới hạn và tra mã
   * @param consent đồng ý điều khoản, chỉ có ở mục đích {@link OtpPurpose#REGISTER}
   * @throws OtpSendLimitException khi email đã vượt giới hạn gửi mã
   * @throws OtpDeliveryException khi dịch vụ email lỗi
   */
  public SentOtp send(
      String email,
      String emailNormalized,
      OtpPurpose purpose,
      Consent consent,
      DeviceInfo device) {
    NewOtp created = create(emailNormalized, purpose, consent, device);
    try {
      mailSender.send(
          email, subject(purpose, created.code()), body(created.code(), created.ttlMinutes()));
    } catch (RuntimeException e) {
      // Không ghi mã hay địa chỉ email vào log
      log.warn("Không gửi được email mã xác nhận ({}): {}", purpose, e.getClass().getSimpleName());
      throw new OtpDeliveryException(e);
    }
    return created.sent();
  }

  /**
   * Như {@link #send} nhưng không để lộ email có tài khoản hay không (ADM-24 E1): email được gửi
   * sau khi giao dịch commit nên thời gian trả lời như nhau, và email không có tài khoản vẫn được
   * ghi một mã để giới hạn gửi và lượt nhập sai giống hệt. Gửi lỗi thì không báo cho người dùng.
   *
   * @param recipient email của tài khoản; {@code null} khi không có tài khoản, không gửi gì
   * @throws OtpSendLimitException khi email đã vượt giới hạn gửi mã
   */
  public SentOtp sendWithoutDisclosure(
      String recipient, String emailNormalized, OtpPurpose purpose, DeviceInfo device) {
    NewOtp created = create(emailNormalized, purpose, null, device);
    if (recipient != null) {
      publisher.publishEvent(
          new OtpMail(
              created.id(),
              recipient,
              subject(purpose, created.code()),
              body(created.code(), created.ttlMinutes())));
    }
    return created.sent();
  }

  private record NewOtp(long id, String code, int ttlMinutes, SentOtp sent) {}

  /** Kiểm tra giới hạn, hủy mã cũ cùng mục đích và lưu mã mới. */
  private NewOtp create(
      String emailNormalized, OtpPurpose purpose, Consent consent, DeviceInfo device) {
    checkSendLimit(emailNormalized, device);
    Instant now = Instant.now(clock);
    int ttlMinutes = params.getInt(ParamKey.AUTH_OTP_TTL_MINUTES);
    String code = newCode();

    otps.invalidateActive(emailNormalized, purpose, now);
    EmailOtp otp = new EmailOtp();
    otp.setEmailNormalized(emailNormalized);
    otp.setPurpose(purpose);
    otp.setCodeHash(passwordEncoder.encode(code));
    otp.setSentAt(now);
    otp.setExpiresAt(now.plus(Duration.ofMinutes(ttlMinutes)));
    otp.setFailedAttempts(0);
    if (device != null) {
      otp.setIpAddress(device.ipAddress());
      otp.setDeviceId(device.deviceId());
    }
    if (consent != null) {
      otp.setTermsVersionId(consent.termsVersionId());
      otp.setSensitiveVersionId(consent.sensitiveVersionId());
      otp.setConsentedAt(consent.consentedAt());
    }
    otps.save(otp);
    return new NewOtp(
        otp.getId(),
        code,
        ttlMinutes,
        new SentOtp(
            now,
            otp.getExpiresAt(),
            now.plusSeconds(params.getInt(ParamKey.AUTH_OTP_RESEND_SECONDS))));
  }

  /** BR-08 của APP-04: tiêu đề theo mục đích, có mã. */
  static String subject(OtpPurpose purpose, String code) {
    return switch (purpose) {
      case REGISTER -> "Mã xác nhận đăng ký GoTogether: " + code;
      case RESET_PASSWORD -> "Mã đặt lại mật khẩu GoTogether: " + code;
      case DELETE_ACCOUNT, EXPORT_DATA -> "Mã xác nhận GoTogether: " + code;
    };
  }

  /** BR-08 của APP-04: mã, thời hạn, lời nhắc không chia sẻ, câu bỏ qua nếu không yêu cầu. */
  static String body(String code, int ttlMinutes) {
    return """
        Xin chào,

        Mã xác nhận GoTogether của bạn là: %s

        Mã có hiệu lực trong %d phút. Không chia sẻ mã này cho bất kỳ ai, kể cả người tự nhận là \
        nhân viên GoTogether.

        Nếu bạn không yêu cầu, hãy bỏ qua email này.

        GoTogether
        """
        .formatted(code, ttlMinutes);
  }

  static String newCode() {
    return String.format("%06d", RANDOM.nextInt(1_000_000));
  }

  /** Số phút còn lại, làm tròn lên, tối thiểu 1. */
  static long minutesUntil(Instant until, Instant now) {
    long seconds = Math.max(0, Duration.between(now, until).toSeconds());
    return Math.max(1, (seconds + 59) / 60);
  }
}
