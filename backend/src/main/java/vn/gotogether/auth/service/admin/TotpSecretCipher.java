package vn.gotogether.auth.service.admin;

import java.nio.ByteBuffer;
import java.nio.charset.StandardCharsets;
import java.security.GeneralSecurityException;
import java.security.SecureRandom;
import java.util.Base64;
import javax.crypto.Cipher;
import javax.crypto.SecretKey;
import javax.crypto.spec.GCMParameterSpec;
import javax.crypto.spec.SecretKeySpec;
import org.springframework.stereotype.Component;
import vn.gotogether.shared.config.AppProperties;

/**
 * Mã hóa khóa xác thực 2 bước trước khi lưu cột {@code admin_account.totp_secret_enc} (AES-256-GCM,
 * khóa {@code app.admin-auth.totp-encryption-key}). DB bị lộ thì vẫn không tạo được mã 2 bước.
 *
 * <p>Thiếu khóa thì báo lỗi khi dùng lần đầu (không chặn khởi động máy chủ): web admin chưa đăng
 * nhập được, app người chơi không bị ảnh hưởng.
 */
@Component
class TotpSecretCipher {

  private static final int IV_BYTES = 12;
  private static final int TAG_BITS = 128;
  private static final SecureRandom RANDOM = new SecureRandom();

  private final String encodedKey;
  private volatile SecretKey key;

  TotpSecretCipher(AppProperties props) {
    this.encodedKey = props.adminAuth() == null ? null : props.adminAuth().totpEncryptionKey();
  }

  String encrypt(String secret) {
    try {
      byte[] iv = new byte[IV_BYTES];
      RANDOM.nextBytes(iv);
      Cipher cipher = Cipher.getInstance("AES/GCM/NoPadding");
      cipher.init(Cipher.ENCRYPT_MODE, key(), new GCMParameterSpec(TAG_BITS, iv));
      byte[] encrypted = cipher.doFinal(secret.getBytes(StandardCharsets.US_ASCII));
      return Base64.getEncoder()
          .encodeToString(
              ByteBuffer.allocate(iv.length + encrypted.length).put(iv).put(encrypted).array());
    } catch (GeneralSecurityException e) {
      throw new IllegalStateException("Không mã hóa được khóa xác thực 2 bước", e);
    }
  }

  String decrypt(String stored) {
    try {
      byte[] all = Base64.getDecoder().decode(stored);
      Cipher cipher = Cipher.getInstance("AES/GCM/NoPadding");
      cipher.init(Cipher.DECRYPT_MODE, key(), new GCMParameterSpec(TAG_BITS, all, 0, IV_BYTES));
      byte[] plain = cipher.doFinal(all, IV_BYTES, all.length - IV_BYTES);
      return new String(plain, StandardCharsets.US_ASCII);
    } catch (GeneralSecurityException | IllegalArgumentException e) {
      throw new IllegalStateException("Không giải mã được khóa xác thực 2 bước", e);
    }
  }

  private SecretKey key() {
    SecretKey k = key;
    if (k == null) {
      if (encodedKey == null || encodedKey.isBlank()) {
        throw new IllegalStateException(
            "Chưa cấu hình app.admin-auth.totp-encryption-key (ADMIN_TOTP_KEY)");
      }
      byte[] bytes = Base64.getDecoder().decode(encodedKey.strip());
      if (bytes.length != 32) {
        throw new IllegalStateException("ADMIN_TOTP_KEY phải là 32 byte dạng base64");
      }
      k = new SecretKeySpec(bytes, "AES");
      key = k;
    }
    return k;
  }
}
