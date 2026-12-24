package vn.gotogether.auth.dto.response;

import java.time.Duration;
import vn.gotogether.auth.service.otp.EmailOtpSender.SentOtp;

/**
 * Như nhau dù email có tài khoản hay không (ADM-24 E1). Trả khoảng thời gian thay vì giờ để không
 * phụ thuộc đồng hồ máy người dùng.
 */
public record WebDeletionCodeResponse(long ttlMinutes, long resendAfterSeconds) {

  public static WebDeletionCodeResponse of(SentOtp sent) {
    return new WebDeletionCodeResponse(
        Duration.between(sent.sentAt(), sent.expiresAt()).toMinutes(),
        Duration.between(sent.sentAt(), sent.resendAvailableAt()).toSeconds());
  }
}
