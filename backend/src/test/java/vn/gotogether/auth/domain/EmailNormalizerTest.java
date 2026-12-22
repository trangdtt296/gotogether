package vn.gotogether.auth.domain;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;

class EmailNormalizerTest {

  @ParameterizedTest(name = "{0} → {1}")
  @CsvSource({
    // Ví dụ trong APP-49 BR-03
    "minh.anh+go@googlemail.com, minhanh@gmail.com",
    "minhanh@gmail.com, minhanh@gmail.com",
    "'  Minh.Anh@Gmail.com ', minhanh@gmail.com",
    "a.b.c+x+y@gmail.com, abc@gmail.com",
    // Tên miền khác chỉ đổi chữ thường, giữ dấu chấm và dấu +
    "Minh.Anh+go@Yahoo.com, minh.anh+go@yahoo.com",
    "abc@privaterelay.appleid.com, abc@privaterelay.appleid.com",
    "x@sub.gmail.com, x@sub.gmail.com"
  })
  void QD44_chuanHoaEmailKhiKiemTraTrung(String input, String expected) {
    assertThat(EmailNormalizer.normalize(input)).isEqualTo(expected);
  }

  @ParameterizedTest
  @CsvSource({"khong-co-a-cong, khong-co-a-cong", "@gmail.com, @gmail.com", "ab@, ab@"})
  void sai_dinh_dang_thi_chi_doi_chu_thuong(String input, String expected) {
    assertThat(EmailNormalizer.normalize(input)).isEqualTo(expected);
  }

  @Test
  void BR03_lamSachChiBoKhoangTrangVaDoiChuThuong() {
    assertThat(EmailNormalizer.clean("  Minh.Anh+go@GMAIL.com "))
        .isEqualTo("minh.anh+go@gmail.com");
    assertThat(EmailNormalizer.clean(null)).isEmpty();
  }
}
