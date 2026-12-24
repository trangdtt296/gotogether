package vn.gotogether.shared.security;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;

/** Bảng vai trò và quyền của ADM-23 (QĐ-63). */
class AdminRoleTest {

  @Test
  void ADM23_quanTriToanQuyen() {
    assertThat(AdminRole.ADMIN.has("ADM-22")).isTrue();
    assertThat(AdminRole.ADMIN.has("ADM-23")).isTrue();
    assertThat(AdminRole.ADMIN.has("ADM-09:SCAN")).isTrue();
    assertThat(AdminRole.ADMIN.has("ADM-25")).isTrue();
  }

  @Test
  void ADM02_noiDungKiemDuyetChiXemDashboard() {
    for (AdminRole role : new AdminRole[] {AdminRole.CONTENT, AdminRole.MODERATOR}) {
      assertThat(role.has("ADM-02:VIEW")).isTrue();
      assertThat(role.has("ADM-02")).as("Không xuất Excel").isFalse();
    }
    assertThat(AdminRole.SHOP_STAFF.has("ADM-02:VIEW")).isFalse();
  }

  @Test
  void ADM23_noiDung() {
    assertThat(AdminRole.CONTENT.has("ADM-03")).isTrue();
    assertThat(AdminRole.CONTENT.has("ADM-07")).isTrue();
    assertThat(AdminRole.CONTENT.has("ADM-21")).isTrue();
    assertThat(AdminRole.CONTENT.has("ADM-18:VIEW")).isTrue();
    assertThat(AdminRole.CONTENT.has("ADM-18")).as("ADM-18 chỉ được xem").isFalse();
    assertThat(AdminRole.CONTENT.has("ADM-22")).isFalse();
    assertThat(AdminRole.CONTENT.has("ADM-16")).isFalse();
  }

  @Test
  void ADM23_kiemDuyet() {
    assertThat(AdminRole.MODERATOR.has("ADM-15")).isTrue();
    assertThat(AdminRole.MODERATOR.has("ADM-16")).isTrue();
    assertThat(AdminRole.MODERATOR.has("ADM-17")).isTrue();
    assertThat(AdminRole.MODERATOR.has("ADM-03")).isFalse();
  }

  @Test
  void ADM23_taiTroGomCaQuetVoucher() {
    assertThat(AdminRole.SPONSOR.has("ADM-08")).isTrue();
    assertThat(AdminRole.SPONSOR.has("ADM-09")).isTrue();
    assertThat(AdminRole.SPONSOR.has("ADM-09:SCAN")).isTrue();
    assertThat(AdminRole.SPONSOR.has("ADM-10")).isTrue();
    assertThat(AdminRole.SPONSOR.has("ADM-16")).isFalse();
  }

  @Test
  void QD63_nhanVienQuanChiQuetVoucher() {
    assertThat(AdminRole.SHOP_STAFF.has("ADM-09:SCAN")).isTrue();
    assertThat(AdminRole.SHOP_STAFF.has("ADM-09")).isFalse();
    assertThat(AdminRole.SHOP_STAFF.has("ADM-08")).isFalse();
    assertThat(AdminRole.SHOP_STAFF.has("ADM-16")).isFalse();
    assertThat(AdminRole.SHOP_STAFF.isLimited()).isTrue();
  }

  @Test
  void QD63_nhanVienSoatVeChiSoatVe() {
    assertThat(AdminRole.TICKET_STAFF.has("ADM-14:SCAN")).isTrue();
    assertThat(AdminRole.TICKET_STAFF.has("ADM-14")).isFalse();
    assertThat(AdminRole.TICKET_STAFF.has("ADM-09:SCAN")).isFalse();
    assertThat(AdminRole.TICKET_STAFF.isLimited()).isTrue();
  }
}
