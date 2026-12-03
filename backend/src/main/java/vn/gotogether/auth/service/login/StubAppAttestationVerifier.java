package vn.gotogether.auth.service.login;

import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;
import vn.gotogether.auth.domain.AttestationStatus;
import vn.gotogether.auth.domain.DevicePlatform;

/**
 * Bản tạm của {@link AppAttestationVerifier} khi chưa tích hợp Play Integrity / App Attest thật.
 *
 * <ul>
 *   <li>Không có mã: {@link AttestationStatus#UNSUPPORTED} (ngưỡng giảm một nửa, BR-13).
 *   <li>Khi bật {@code app.auth.dev-stubs} (dev, test): mã {@code "valid"} là hợp lệ, mã {@code
 *       "invalid"} bị từ chối (để thử AT-05), mã khác coi như không hỗ trợ.
 *   <li>Khi tắt (prod): mọi thiết bị coi như không hỗ trợ, áp ngưỡng chặt hơn.
 * </ul>
 *
 * TODO(KAN-24, BR-13): thay bằng bản gọi Google Play Integrity API và Apple App Attest.
 */
@Slf4j
@Component
class StubAppAttestationVerifier implements AppAttestationVerifier {

  static final String DEV_VALID = "valid";
  static final String DEV_INVALID = "invalid";

  private final boolean devStubs;

  StubAppAttestationVerifier(@Value("${app.auth.dev-stubs:false}") boolean devStubs) {
    this.devStubs = devStubs;
  }

  @Override
  public AttestationStatus verify(String token, DevicePlatform platform) {
    if (token == null || token.isBlank() || !devStubs) {
      return AttestationStatus.UNSUPPORTED;
    }
    return switch (token) {
      case DEV_VALID -> AttestationStatus.VALID;
      case DEV_INVALID -> AttestationStatus.INVALID;
      default -> AttestationStatus.UNSUPPORTED;
    };
  }
}
