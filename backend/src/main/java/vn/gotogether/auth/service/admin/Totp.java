package vn.gotogether.auth.service.admin;

import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.security.GeneralSecurityException;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.time.Instant;
import java.util.OptionalLong;
import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;

/**
 * Mã xác thực 2 bước 6 số theo thời gian (TOTP, RFC 6238: HMAC-SHA1, bước 30 giây), tương thích
 * Google Authenticator, Microsoft Authenticator, Authy… (ADM-01 BR-04, V-04).
 */
final class Totp {

  static final int DIGITS = 6;
  static final long STEP_SECONDS = 30;

  /** Chấp nhận lệch 1 bước (±30 giây) do đồng hồ điện thoại chạy lệch. */
  static final int ALLOWED_DRIFT_STEPS = 1;

  private static final String BASE32 = "ABCDEFGHIJKLMNOPQRSTUVWXYZ234567";
  private static final SecureRandom RANDOM = new SecureRandom();

  private Totp() {}

  /** Khóa mới 160 bit, dạng base32 (32 ký tự) để người dùng nhập tay nếu không quét được QR. */
  static String newSecret() {
    byte[] bytes = new byte[20];
    RANDOM.nextBytes(bytes);
    return base32Encode(bytes);
  }

  /** Địa chỉ {@code otpauth://} cho mã QR. */
  static String otpauthUri(String issuer, String account, String secret) {
    String label = encode(issuer) + ":" + encode(account);
    return "otpauth://totp/%s?secret=%s&issuer=%s&algorithm=SHA1&digits=%d&period=%d"
        .formatted(label, secret, encode(issuer), DIGITS, STEP_SECONDS);
  }

  /**
   * Kiểm tra mã. Bước đã dùng ({@code lastUsedStep}) và các bước trước đó không được dùng lại.
   *
   * @return bước khớp, rỗng nếu sai
   */
  static OptionalLong verify(String secret, String code, Instant now, Long lastUsedStep) {
    if (code == null || code.length() != DIGITS || !code.chars().allMatch(Character::isDigit)) {
      return OptionalLong.empty();
    }
    byte[] key = base32Decode(secret);
    long current = now.getEpochSecond() / STEP_SECONDS;
    for (long step = current - ALLOWED_DRIFT_STEPS; step <= current + ALLOWED_DRIFT_STEPS; step++) {
      if (lastUsedStep != null && step <= lastUsedStep) {
        continue;
      }
      byte[] expected = codeAt(key, step).getBytes(StandardCharsets.US_ASCII);
      if (MessageDigest.isEqual(expected, code.getBytes(StandardCharsets.US_ASCII))) {
        return OptionalLong.of(step);
      }
    }
    return OptionalLong.empty();
  }

  /** Mã của một bước thời gian (RFC 4226 mục 5.3). */
  static String codeAt(byte[] key, long step) {
    try {
      Mac mac = Mac.getInstance("HmacSHA1");
      mac.init(new SecretKeySpec(key, "HmacSHA1"));
      byte[] hash = mac.doFinal(longToBytes(step));
      int offset = hash[hash.length - 1] & 0x0f;
      int binary =
          ((hash[offset] & 0x7f) << 24)
              | ((hash[offset + 1] & 0xff) << 16)
              | ((hash[offset + 2] & 0xff) << 8)
              | (hash[offset + 3] & 0xff);
      return String.format("%06d", binary % 1_000_000);
    } catch (GeneralSecurityException e) {
      throw new IllegalStateException("JVM không có HmacSHA1", e);
    }
  }

  private static byte[] longToBytes(long value) {
    byte[] result = new byte[8];
    for (int i = 7; i >= 0; i--) {
      result[i] = (byte) (value & 0xff);
      value >>= 8;
    }
    return result;
  }

  static String base32Encode(byte[] data) {
    StringBuilder out = new StringBuilder();
    int buffer = 0;
    int bits = 0;
    for (byte b : data) {
      buffer = (buffer << 8) | (b & 0xff);
      bits += 8;
      while (bits >= 5) {
        out.append(BASE32.charAt((buffer >> (bits - 5)) & 31));
        bits -= 5;
      }
    }
    if (bits > 0) {
      out.append(BASE32.charAt((buffer << (5 - bits)) & 31));
    }
    return out.toString();
  }

  static byte[] base32Decode(String value) {
    String clean = value.replace("=", "").replace(" ", "").toUpperCase();
    byte[] out = new byte[clean.length() * 5 / 8];
    int buffer = 0;
    int bits = 0;
    int index = 0;
    for (char c : clean.toCharArray()) {
      int v = BASE32.indexOf(c);
      if (v < 0) {
        throw new IllegalArgumentException("Khóa base32 không hợp lệ");
      }
      buffer = (buffer << 5) | v;
      bits += 5;
      if (bits >= 8) {
        out[index++] = (byte) ((buffer >> (bits - 8)) & 0xff);
        bits -= 8;
      }
    }
    return out;
  }

  private static String encode(String value) {
    return URLEncoder.encode(value, StandardCharsets.UTF_8).replace("+", "%20");
  }
}
