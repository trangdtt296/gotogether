package vn.gotogether.auth;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.timeout;
import static org.mockito.Mockito.verify;
import static org.springframework.security.test.web.servlet.setup.SecurityMockMvcConfigurers.springSecurity;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.util.concurrent.ThreadLocalRandom;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.web.context.WebApplicationContext;
import vn.gotogether.shared.mail.AppMailSender;

/**
 * Tiêu chí nghiệm thu phía máy chủ của ADM-01. Không chạy trong {@code @Transactional}: email cảnh
 * báo khóa gửi sau khi commit. Dữ liệu dùng email có tiền tố {@code zta01…}, dọn ở {@link
 * #cleanUp()}. Tham số ADM-22 dùng giá trị mặc định (sai tối đa 5 lần, khóa 15 phút).
 */
@SpringBootTest
class AdminLoginAcceptanceIntegrationTest {

  private static final String PASSWORD = "Matkhau@123";

  @Autowired WebApplicationContext context;
  @Autowired JdbcTemplate jdbc;
  @Autowired PasswordEncoder passwordEncoder;
  @MockitoBean AppMailSender mailSender;

  MockMvc mvc;
  String prefix;
  String email;
  String ip;

  @BeforeEach
  void setUp() {
    mvc = MockMvcBuilders.webAppContextSetup(context).apply(springSecurity()).build();
    int n = ThreadLocalRandom.current().nextInt(100_000, 999_999);
    prefix = "zta01" + n;
    email = prefix + "@test.invalid";
    ip = "10.101." + (n % 250) + "." + (n / 1000 % 250);
  }

  @AfterEach
  void cleanUp() {
    // admin_audit_log chỉ ghi thêm (ADM-25 BR-01) nên không dọn được; dòng của test mang IP riêng
    jdbc.update(
        "DELETE FROM admin_session WHERE admin_id IN (SELECT id FROM admin_account WHERE email = ?)",
        email);
    jdbc.update("DELETE FROM admin_account WHERE email = ?", email);
    jdbc.update("DELETE FROM sponsor WHERE name = ?", prefix);
    jdbc.update("DELETE FROM security_event_log WHERE ip_address = ?", ip);
    jdbc.update("DELETE FROM app_user WHERE email_normalized = ?", email);
  }

  @Test
  void AT01_ADM01_sai4LanRoiSaiLanThu5ThiKhoa15PhutGuiEmailVaDungMatKhauVanBiChan()
      throws Exception {
    createAdmin("ADMIN", null);
    for (int i = 1; i <= 4; i++) {
      login(email, "Sai@Matkhau1")
          .andExpect(status().isUnauthorized())
          .andExpect(jsonPath("$.code").value("MSG-A01-01"));
    }

    // Lần sai thứ 5: khóa 15 phút, MSG-A01-02
    login(email, "Sai@Matkhau1")
        .andExpect(status().isLocked())
        .andExpect(jsonPath("$.code").value("MSG-A01-02"))
        .andExpect(jsonPath("$.detail").value(org.hamcrest.Matchers.containsString("15")));
    double seconds =
        jdbc.queryForObject(
            "SELECT extract(epoch FROM password_locked_until - now()) FROM admin_account"
                + " WHERE email = ?",
            Double.class,
            email);
    double minutes = seconds / 60;
    assertThat(minutes).isBetween(13.0, 15.0);

    // Gửi email cảnh báo tới đúng tài khoản
    verify(mailSender, timeout(5000)).send(eq(email), anyString(), anyString());

    // Nhập đúng trong 15 phút vẫn bị chặn, không tạo phiên
    login(email, PASSWORD)
        .andExpect(status().isLocked())
        .andExpect(jsonPath("$.code").value("MSG-A01-02"));
    assertThat(sessions()).isZero();
  }

  @Test
  void AT02_ADM01_emailNguoiChoiAppKhongCoTaiKhoanQuanTriThiMSGA0101VaKhongTaoPhien()
      throws Exception {
    jdbc.update(
        "INSERT INTO app_user (username, email, email_normalized, password_hash, status)"
            + " VALUES (?, ?, ?, ?, 'ACTIVE')",
        prefix,
        email,
        email,
        passwordEncoder.encode(PASSWORD));

    login(email, PASSWORD)
        .andExpect(status().isUnauthorized())
        .andExpect(jsonPath("$.code").value("MSG-A01-01"));
    assertThat(sessions()).isZero();
  }

  @Test
  void AT03_ADM01_nhanVienQuanDangNhapDungThiTraVaiTroDeVaoThangTrangQuetVoucher()
      throws Exception {
    long sponsor =
        jdbc.queryForObject(
            "INSERT INTO sponsor (name) VALUES (?) RETURNING id", Long.class, prefix);
    createAdmin("SHOP_STAFF", sponsor);

    login(email, PASSWORD)
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.step").value("AUTHENTICATED"))
        .andExpect(jsonPath("$.role").value("SHOP_STAFF"))
        .andExpect(jsonPath("$.accessToken").isNotEmpty());
    assertThat(sessions()).isEqualTo(1);
  }

  private void createAdmin(String role, Long sponsorId) {
    jdbc.update(
        "INSERT INTO admin_account (email, full_name, role, sponsor_id, status, password_hash)"
            + " VALUES (?, 'Test', ?, ?, 'ACTIVE', ?)",
        email,
        role,
        sponsorId,
        passwordEncoder.encode(PASSWORD));
  }

  private long sessions() {
    return jdbc.queryForObject(
        "SELECT count(*) FROM admin_session WHERE admin_id IN"
            + " (SELECT id FROM admin_account WHERE email = ?)",
        Long.class,
        email);
  }

  private ResultActions login(String address, String password) throws Exception {
    return mvc.perform(
        post("/auth/admin/login")
            .with(
                r -> {
                  r.setRemoteAddr(ip);
                  return r;
                })
            .contentType(MediaType.APPLICATION_JSON)
            .content("{\"email\":\"%s\",\"password\":\"%s\"}".formatted(address, password)));
  }
}
