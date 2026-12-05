package vn.gotogether.users.service;

import java.nio.ByteBuffer;
import java.nio.charset.StandardCharsets;
import java.security.GeneralSecurityException;
import java.security.SecureRandom;
import java.time.LocalDate;
import java.util.Base64;
import javax.crypto.Cipher;
import javax.crypto.SecretKey;
import javax.crypto.spec.GCMParameterSpec;
import javax.crypto.spec.SecretKeySpec;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

/**
 * Mã hóa ngày sinh trước khi lưu cột {@code app_user.birth_date_enc} (BR-03 của APP-05, NFR-06):
 * AES-256-GCM, khóa {@code app.users.birth-date-key} (biến {@code BIRTH_DATE_KEY}, base64 32 byte).
 *
 * <p>Thiếu khóa thì báo lỗi khi lưu hồ sơ lần đầu, không chặn khởi động máy chủ.
 */
@Component
class BirthDateCipher {

  private static final int IV_BYTES = 12;
  private static final int TAG_BITS = 128;
  private static final SecureRandom RANDOM = new SecureRandom();

  private final String encodedKey;
  private volatile SecretKey key;

  BirthDateCipher(@Value("${app.users.birth-date-key:}") String encodedKey) {
    this.encodedKey = encodedKey;
  }

  String encrypt(LocalDate birthDate) {
    try {
      byte[] iv = new byte[IV_BYTES];
      RANDOM.nextBytes(iv);
      Cipher cipher = Cipher.getInstance("AES/GCM/NoPadding");
      cipher.init(Cipher.ENCRYPT_MODE, key(), new GCMParameterSpec(TAG_BITS, iv));
      byte[] encrypted = cipher.doFinal(birthDate.toString().getBytes(StandardCharsets.US_ASCII));
      return Base64.getEncoder()
          .encodeToString(
              ByteBuffer.allocate(iv.length + encrypted.length).put(iv).put(encrypted).array());
    } catch (GeneralSecurityException e) {
      throw new IllegalStateException("Không mã hóa được ngày sinh", e);
    }
  }

  LocalDate decrypt(String stored) {
    try {
      byte[] all = Base64.getDecoder().decode(stored);
      Cipher cipher = Cipher.getInstance("AES/GCM/NoPadding");
      cipher.init(Cipher.DECRYPT_MODE, key(), new GCMParameterSpec(TAG_BITS, all, 0, IV_BYTES));
      byte[] plain = cipher.doFinal(all, IV_BYTES, all.length - IV_BYTES);
      return LocalDate.parse(new String(plain, StandardCharsets.US_ASCII));
    } catch (GeneralSecurityException | IllegalArgumentException e) {
      throw new IllegalStateException("Không giải mã được ngày sinh", e);
    }
  }

  private SecretKey key() {
    SecretKey k = key;
    if (k == null) {
      if (encodedKey == null || encodedKey.isBlank()) {
        throw new IllegalStateException("Chưa cấu hình app.users.birth-date-key (BIRTH_DATE_KEY)");
      }
      byte[] bytes = Base64.getDecoder().decode(encodedKey.strip());
      if (bytes.length != 32) {
        throw new IllegalStateException("BIRTH_DATE_KEY phải là 32 byte dạng base64");
      }
      k = new SecretKeySpec(bytes, "AES");
      key = k;
    }
    return k;
  }
}
