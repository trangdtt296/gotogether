package vn.gotogether.shared.security;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;

/** QĐ-70: quy tắc mật khẩu chung cho app (APP-52 BR-04) và quản trị (ADM-01 BR-02). */
class PasswordPolicyTest {

  @ParameterizedTest
  @ValueSource(strings = {"Abcdef1!", "QuanTri@2026", "Mậtkhẩu9#", "Ab1_cdefghijklmnopqr"})
  void QD70_matKhauHopLe(String password) {
    assertThat(PasswordPolicy.isValid(password)).isTrue();
  }

  @ParameterizedTest
  @ValueSource(
      strings = {
        "Abcde1!", // 7 ký tự
        "Ab1!cdefghijklmnopqrs", // 21 ký tự
        "abcdef1!", // thiếu chữ hoa
        "ABCDEF1!", // thiếu chữ thường
        "Abcdefg!", // thiếu số
        "Abcdefg1", // thiếu ký tự đặc biệt
        "Mậtkhẩu9", // chữ có dấu không tính là ký tự đặc biệt
        "Abcd 1!x", // có dấu cách
        "Abcd\t1!x", // có tab
        ""
      })
  void QD70_matKhauKhongHopLe(String password) {
    assertThat(PasswordPolicy.isValid(password)).isFalse();
  }

  @Test
  void QD70_bienDoDai8Va20() {
    assertThat(PasswordPolicy.isValid("Ab1!" + "x".repeat(4))).isTrue();
    assertThat(PasswordPolicy.isValid("Ab1!" + "x".repeat(16))).isTrue();
    assertThat(PasswordPolicy.isValid(null)).isFalse();
  }
}
