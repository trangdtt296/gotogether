package vn.gotogether.shared.security;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;

class PasswordPolicyTest {

  @ParameterizedTest
  @ValueSource(
      strings = {"abcdefg1", "Abc12345", "matkhau#2026!", "Mậtkhẩu9", "a1234567890123456789"})
  void APP52_BR04_matKhauHopLe(String password) {
    assertThat(PasswordPolicy.isValidAppPassword(password)).isTrue();
  }

  @ParameterizedTest
  @ValueSource(
      strings = {
        "abc1234", // 7 ký tự
        "abcdefgh", // không có số
        "12345678", // không có chữ
        "abcd 1234", // có dấu cách
        "abcd\t1234", // có tab
        ""
      })
  void APP52_BR04_matKhauKhongHopLe(String password) {
    assertThat(PasswordPolicy.isValidAppPassword(password)).isFalse();
  }

  @org.junit.jupiter.api.Test
  void APP52_BR04_toiDa64KyTu() {
    String p64 = "a1" + "x".repeat(62);
    assertThat(PasswordPolicy.isValidAppPassword(p64)).isTrue();
    assertThat(PasswordPolicy.isValidAppPassword(p64 + "y")).isFalse();
    assertThat(PasswordPolicy.isValidAppPassword(null)).isFalse();
  }

  @org.junit.jupiter.api.Test
  void QD69_matKhauAdminToiDa64KyTu() {
    String p64 = "Ab1" + "x".repeat(61);
    assertThat(PasswordPolicy.isValidAdminPassword(p64)).isTrue();
    assertThat(PasswordPolicy.isValidAdminPassword(p64 + "y")).isFalse();
  }

  @ParameterizedTest
  @ValueSource(strings = {"Abcdefghijk1", "QuanTri2026!x"})
  void ADM01_BR02_matKhauAdminHopLe(String password) {
    assertThat(PasswordPolicy.isValidAdminPassword(password)).isTrue();
  }

  @ParameterizedTest
  @ValueSource(
      strings = {
        "Abcdefghij1", // 11 ký tự
        "abcdefghijk1", // thiếu chữ hoa
        "ABCDEFGHIJK1", // thiếu chữ thường
        "Abcdefghijkl" // thiếu số
      })
  void ADM01_BR02_matKhauAdminKhongHopLe(String password) {
    assertThat(PasswordPolicy.isValidAdminPassword(password)).isFalse();
  }
}
