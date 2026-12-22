package vn.gotogether.shared.security;

import static org.assertj.core.api.Assertions.assertThat;

import java.nio.charset.StandardCharsets;
import org.junit.jupiter.api.Test;

class PrehashedBCryptPasswordEncoderTest {

  private final PrehashedBCryptPasswordEncoder encoder = new PrehashedBCryptPasswordEncoder();

  @Test
  void APP52_BR08_bamVaKiemTraMatKhau() {
    String hash = encoder.encode("matkhau123");
    assertThat(hash).hasSize(60).doesNotContain("matkhau123");
    assertThat(encoder.matches("matkhau123", hash)).isTrue();
    assertThat(encoder.matches("Matkhau123", hash)).as("phân biệt hoa thường").isFalse();
    assertThat(encoder.matches(null, hash)).isFalse();
  }

  @Test
  void QD69_matKhauDaiHon72ByteDuocBamTronVen() {
    // 64 ký tự có dấu: 1 + 63 × 3 byte = 190 byte UTF-8
    String base = "1" + "ệ".repeat(63);
    assertThat(base.getBytes(StandardCharsets.UTF_8).length).isGreaterThan(72);
    String hash = encoder.encode(base);

    assertThat(encoder.matches(base, hash)).isTrue();
    // Chỉ khác ký tự cuối (sau byte 72) cũng phải bị từ chối
    String lastDiffers = base.substring(0, base.length() - 1) + "ế";
    assertThat(encoder.matches(lastDiffers, hash)).isFalse();
  }
}
