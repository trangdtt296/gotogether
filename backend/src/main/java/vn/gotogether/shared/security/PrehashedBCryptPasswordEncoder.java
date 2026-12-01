package vn.gotogether.shared.security;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.util.Base64;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;

/**
 * BCrypt chỉ xử lý tối đa 72 byte. Mật khẩu 64 ký tự có chữ có dấu có thể dài hơn (QĐ-69), nên băm
 * SHA-256 trước rồi mới BCrypt; mã base64 của SHA-256 dài 44 byte, mọi mật khẩu đều được băm trọn,
 * không bị cắt. Kết quả 60 ký tự, vừa cột {@code password_hash VARCHAR(100)}.
 */
public class PrehashedBCryptPasswordEncoder implements PasswordEncoder {

  private final BCryptPasswordEncoder bcrypt = new BCryptPasswordEncoder();

  @Override
  public String encode(CharSequence rawPassword) {
    return bcrypt.encode(prehash(rawPassword));
  }

  @Override
  public boolean matches(CharSequence rawPassword, String encodedPassword) {
    return rawPassword != null && bcrypt.matches(prehash(rawPassword), encodedPassword);
  }

  private static String prehash(CharSequence raw) {
    try {
      byte[] digest =
          MessageDigest.getInstance("SHA-256")
              .digest(raw.toString().getBytes(StandardCharsets.UTF_8));
      return Base64.getEncoder().encodeToString(digest);
    } catch (NoSuchAlgorithmException e) {
      throw new IllegalStateException("JVM không có SHA-256", e);
    }
  }
}
