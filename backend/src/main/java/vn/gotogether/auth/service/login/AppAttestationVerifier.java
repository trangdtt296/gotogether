package vn.gotogether.auth.service.login;

import vn.gotogether.auth.domain.AttestationStatus;
import vn.gotogether.auth.domain.DevicePlatform;

/**
 * Kiểm tra mã xác thực ứng dụng gửi kèm yêu cầu đăng nhập: App Attest (iOS), Play Integrity
 * (Android) (BR-13 của APP-03, QĐ-47). Biên tích hợp với Apple / Google.
 */
public interface AppAttestationVerifier {

  /**
   * @param token mã app gửi lên; {@code null} hoặc rỗng nghĩa là thiết bị không tạo được mã
   * @param platform hệ điều hành app khai báo
   */
  AttestationStatus verify(String token, DevicePlatform platform);
}
