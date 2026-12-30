package vn.gotogether.auth;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.security.test.web.servlet.setup.SecurityMockMvcConfigurers.springSecurity;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import jakarta.persistence.EntityManager;
import java.util.concurrent.atomic.AtomicInteger;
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
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.context.WebApplicationContext;
import vn.gotogether.shared.mail.AppMailSender;

/**
 * Tiêu chí nghiệm thu APP-03 (AT-01 tới AT-05) chạy thật qua API và database {@code
 * gotogether_dev}. Mỗi test rollback; mỗi test dùng IP / thiết bị riêng để ngưỡng BR-13 không ảnh
 * hưởng lẫn nhau. Tham số ADM-22 dùng giá trị mặc định (khóa tạm 5 lần / 15 phút; 10 lần / thiết
 * bị, 50 lần / IP).
 */
@SpringBootTest
@Transactional
class LoginIntegrationTest {

  private static final String PASSWORD = "Matkhau@123";
  private static final AtomicInteger SEQ = new AtomicInteger();

  @Autowired WebApplicationContext context;
  @Autowired JdbcTemplate jdbc;
  @Autowired PasswordEncoder passwordEncoder;
  @Autowired EntityManager em;
  @MockitoBean AppMailSender mailSender;

  MockMvc mvc;
  String ip;
  String deviceId;

  @BeforeEach
  void setUp() {
    mvc = MockMvcBuilders.webAppContextSetup(context).apply(springSecurity()).build();
    int n = SEQ.incrementAndGet();
    ip = "10.24." + (System.nanoTime() % 250) + "." + n;
    deviceId = "kan24-" + System.nanoTime();
  }

  private long createUser(String username, String email, String status) {
    return jdbc.queryForObject(
        """
        INSERT INTO app_user (username, email, email_normalized, password_hash, status)
        VALUES (?, ?, ?, ?, ?) RETURNING id
        """,
        Long.class,
        username,
        email,
        email,
        passwordEncoder.encode(PASSWORD),
        status);
  }

  private ResultActions login(String identifier, String password, String attestation)
      throws Exception {
    return login(identifier, password, attestation, false);
  }

  private ResultActions login(
      String identifier, String password, String attestation, boolean restore) throws Exception {
    String body =
        """
        {"identifier":"%s","password":"%s","restoreAccount":%s,
         "device":{"deviceId":"%s","deviceName":"Pixel","platform":"ANDROID"},
         "attestationToken":"%s"}
        """
            .formatted(identifier, password, restore, deviceId, attestation);
    return mvc.perform(
        post("/auth/login")
            .with(
                r -> {
                  r.setRemoteAddr(ip);
                  return r;
                })
            .contentType(MediaType.APPLICATION_JSON)
            .content(body));
  }

  private ResultActions socialLogin(String idToken, String consentIds) throws Exception {
    String body =
        """
        {"provider":"GOOGLE","idToken":"%s","consentDocumentIds":%s,
         "device":{"deviceId":"%s","platform":"ANDROID"},"attestationToken":"valid"}
        """
            .formatted(idToken, consentIds, deviceId);
    return mvc.perform(
        post("/auth/login/social")
            .with(
                r -> {
                  r.setRemoteAddr(ip);
                  return r;
                })
            .contentType(MediaType.APPLICATION_JSON)
            .content(body));
  }

  @Test
  void AT_01_APP03_saiLanThu5ThiKhoaTam_googleVanDangNhapDuoc_emailToiDa1LanMoiGio()
      throws Exception {
    long id = createUser("kan24at01", "kan24at01@example.com", "ACTIVE");
    jdbc.update(
        "INSERT INTO user_identity (user_id, provider, provider_subject) VALUES (?, 'GOOGLE', ?)",
        id,
        "GOOGLE|kan24at01");

    // Sai lần 1, 2: MSG-03-03; lần 3, 4: MSG-03-05 kèm số lần thử còn lại
    login("kan24at01", "sai", "valid").andExpect(jsonPath("$.code").value("MSG-03-03"));
    login("kan24at01", "sai", "valid").andExpect(jsonPath("$.code").value("MSG-03-03"));
    login("kan24at01", "sai", "valid")
        .andExpect(jsonPath("$.code").value("MSG-03-05"))
        .andExpect(jsonPath("$.params.n").value(2));
    login("KAN24AT01 ", "sai", "valid")
        .andExpect(jsonPath("$.code").value("MSG-03-05"))
        .andExpect(jsonPath("$.params.n").value(1));

    // Sai lần thứ 5: khóa tạm 15 phút
    login("kan24at01", "sai", "valid")
        .andExpect(status().isLocked())
        .andExpect(jsonPath("$.code").value("MSG-03-04"))
        .andExpect(jsonPath("$.params['số lần tối đa']").value(5))
        .andExpect(jsonPath("$.params['số phút']").value(15));

    // Trong 15 phút, nhập đúng mật khẩu vẫn MSG-03-04
    login("kan24at01", PASSWORD, "valid").andExpect(jsonPath("$.code").value("MSG-03-04"));

    // Google đã liên kết vẫn đăng nhập được
    socialLogin("dev:kan24at01:kan24at01@example.com", "null")
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.result").value("SUCCESS"))
        .andExpect(jsonPath("$.tokens.accessToken").isString());

    // Khóa lần 2 trong cùng giờ (đổi IP để không chạm ngưỡng BR-13): không gửi thêm email
    jdbc.update(
        "UPDATE app_user SET password_locked_until = now() - interval '1 minute' WHERE id = ?", id);
    ip = ip + "9";
    deviceId = deviceId + "-2";
    for (int i = 0; i < 5; i++) {
      login("kan24at01", "sai", "valid");
    }
    login("kan24at01", PASSWORD, "valid").andExpect(jsonPath("$.code").value("MSG-03-04"));
    em.flush();
    // Email gửi sau khi giao dịch commit (test này rollback nên không gửi thật, xem
    // LockAlertAfterCommitIntegrationTest); giới hạn mỗi giờ tính theo nhật ký yêu cầu gửi.
    assertThat(
            jdbc.queryForObject(
                """
                SELECT count(*) FROM security_event_log
                 WHERE user_id = ? AND event_type = 'LOCK_ALERT_EMAIL_SENT'
                """,
                Integer.class,
                id))
        .isEqualTo(1);
  }

  @Test
  void AT_02_APP03_hetThoiGianKhoaThiDangNhapDuoc_boDemVe0() throws Exception {
    long id = createUser("kan24at02", "kan24at02@example.com", "ACTIVE");
    jdbc.update(
        """
        UPDATE app_user SET failed_password_count = 5,
               password_locked_until = now() - interval '1 minute' WHERE id = ?
        """,
        id);

    login("kan24at02@example.com", PASSWORD, "valid")
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.result").value("SUCCESS"))
        .andExpect(jsonPath("$.tokens.refreshToken").isString())
        .andExpect(jsonPath("$.profileCompleted").value(false));
    em.flush();

    assertThat(
            jdbc.queryForObject(
                "SELECT failed_password_count FROM app_user WHERE id = ?", Integer.class, id))
        .isZero();
    assertThat(
            jdbc.queryForObject(
                "SELECT password_locked_until IS NULL FROM app_user WHERE id = ?",
                Boolean.class,
                id))
        .isTrue();
  }

  @Test
  void AT_03_APP03_dinhDanhKhongTonTai_chiMsg03_03_vaBiChanTheoIpNhuTaiKhoanThat()
      throws Exception {
    for (int i = 0; i < 3; i++) {
      login("khongtontai", "sai", "valid")
          .andExpect(status().isUnauthorized())
          .andExpect(jsonPath("$.code").value("MSG-03-03"))
          .andExpect(jsonPath("$.params").doesNotExist());
    }
    // BR-13: tối đa 10 lần thất bại / 15 phút mỗi IP
    for (int i = 3; i < 10; i++) {
      login("khongtontai", "sai", "valid").andExpect(jsonPath("$.code").value("MSG-03-03"));
    }
    login("khongtontai", "sai", "valid")
        .andExpect(status().isTooManyRequests())
        .andExpect(jsonPath("$.code").value("MSG-03-10"))
        .andExpect(jsonPath("$.params['số phút']").value(15));
  }

  @Test
  void AT_04_APP03_taiKhoanChoXoa_hoiKhoiPhuc_khoiPhucThiDangNhap() throws Exception {
    long id = createUser("kan24at04", "kan24at04@example.com", "PENDING_DELETION");
    jdbc.update(
        """
        INSERT INTO account_deletion_request (user_id, source, status, requested_at, purge_after)
        VALUES (?, 'APP', 'PENDING', now() - interval '10 days', now() + interval '20 days')
        """,
        id);

    // MSG-03-12 kèm ngày xóa vĩnh viễn; "Để sau" thì không gọi lại, chưa có phiên
    login("kan24at04", PASSWORD, "valid")
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.result").value("PENDING_DELETION"))
        .andExpect(jsonPath("$.purgeAfter").isString())
        .andExpect(jsonPath("$.tokens").doesNotExist());
    assertThat(jdbc.queryForObject("SELECT status FROM app_user WHERE id = ?", String.class, id))
        .isEqualTo("PENDING_DELETION");

    // "Khôi phục tài khoản": đăng nhập và app hiện MSG-03-14
    login("kan24at04", PASSWORD, "valid", true)
        .andExpect(jsonPath("$.result").value("SUCCESS"))
        .andExpect(jsonPath("$.restored").value(true))
        .andExpect(jsonPath("$.tokens.accessToken").isString());
    em.flush();
    assertThat(jdbc.queryForObject("SELECT status FROM app_user WHERE id = ?", String.class, id))
        .isEqualTo("ACTIVE");
    assertThat(
            jdbc.queryForObject(
                "SELECT status FROM account_deletion_request WHERE user_id = ?", String.class, id))
        .isEqualTo("CANCELLED");
  }

  @Test
  void AT_05_APP03_maPlayIntegrityKhongHopLe_tuChoiMsg03_11() throws Exception {
    createUser("kan24at05", "kan24at05@example.com", "ACTIVE");
    login("kan24at05", PASSWORD, "invalid")
        .andExpect(status().isForbidden())
        .andExpect(jsonPath("$.code").value("MSG-03-11"));
  }

  @Test
  void APP03_BR13_thietBiKhongXacThucDuoc_nguongGiamMotNua() throws Exception {
    for (int i = 0; i < 5; i++) {
      login("khongtontai", "sai", "").andExpect(jsonPath("$.code").value("MSG-03-03"));
    }
    login("khongtontai", "sai", "").andExpect(jsonPath("$.code").value("MSG-03-10"));

    // Chỉ chặn thiết bị đó: máy khác cùng wifi vẫn thử được
    deviceId = "kan24-khac-" + System.nanoTime();
    login("khongtontai", "sai", "").andExpect(jsonPath("$.code").value("MSG-03-03"));
  }

  @Test
  void APP03_BR13_moiThietBiToiDa10LanThatBai() throws Exception {
    addFailures(10, ip, deviceId);
    login("khongtontai", "sai", "valid").andExpect(jsonPath("$.code").value("MSG-03-10"));

    deviceId = "kan24-khac-" + System.nanoTime();
    login("khongtontai", "sai", "valid").andExpect(jsonPath("$.code").value("MSG-03-03"));
  }

  @Test
  void AT_03_APP03_BR13_moiIpToiDa50LanThatBai_tinhChungMoiThietBi() throws Exception {
    addFailures(49, ip, "kan24-may-khac");
    login("khongtontai", "sai", "valid").andExpect(jsonPath("$.code").value("MSG-03-03"));
    login("khongtontai", "sai", "valid").andExpect(jsonPath("$.code").value("MSG-03-10"));
  }

  private void addFailures(int count, String fromIp, String fromDevice) {
    jdbc.update(
        """
        INSERT INTO security_event_log (event_type, identifier, ip_address, device_id, occurred_at)
        SELECT 'LOGIN_FAILED', 'khongtontai', ?, ?, now() FROM generate_series(1, ?)
        """,
        fromIp,
        fromDevice,
        count);
  }

  @Test
  void APP03_V01_V02_oTrongThiMsg03_01_va03_02() throws Exception {
    login("  ", PASSWORD, "valid").andExpect(jsonPath("$.code").value("MSG-03-01"));
    login("ai_do", "", "valid").andExpect(jsonPath("$.code").value("MSG-03-02"));
  }

  @Test
  void APP03_E4_taiKhoanBiKhoaDoViPham_msg01_05() throws Exception {
    createUser("kan24lock", "kan24lock@example.com", "LOCKED");
    login("kan24lock", PASSWORD, "valid")
        .andExpect(status().isForbidden())
        .andExpect(jsonPath("$.code").value("MSG-01-05"));
  }

  @Test
  void APP03_A1_A10_BR07_googleMoi_canDongY_roiTaoTaiKhoanKhongMatKhau() throws Exception {
    long terms =
        jdbc.queryForObject(
            """
            INSERT INTO legal_document_version (doc_type, version_no, content, effective_at)
            VALUES ('TERMS_PRIVACY', 9001, 'test', now() - interval '1 day') RETURNING id
            """,
            Long.class);
    long sensitive =
        jdbc.queryForObject(
            """
            INSERT INTO legal_document_version (doc_type, version_no, content, effective_at)
            VALUES ('SENSITIVE_DATA', 9001, 'test', now() - interval '1 day') RETURNING id
            """,
            Long.class);
    String token = "dev:kan24new:kan24.new.user@gmail.com:Minh Anh";

    socialLogin(token, "null")
        .andExpect(jsonPath("$.result").value("CONSENT_REQUIRED"))
        .andExpect(jsonPath("$.consentDocuments.length()").value(2));

    socialLogin(token, "[" + terms + "," + sensitive + "]")
        .andExpect(jsonPath("$.result").value("SUCCESS"))
        .andExpect(jsonPath("$.newAccount").value(true))
        .andExpect(jsonPath("$.profileCompleted").value(false));
    em.flush();

    assertThat(
            jdbc.queryForObject(
                """
                SELECT username FROM app_user u JOIN user_identity i ON i.user_id = u.id
                 WHERE i.provider_subject = 'GOOGLE|kan24new' AND u.password_hash IS NULL
                """,
                String.class))
        .isEqualTo("kan24newuser");
    assertThat(
            jdbc.queryForObject(
                """
                SELECT count(*) FROM user_consent c JOIN user_identity i ON i.user_id = c.user_id
                 WHERE i.provider_subject = 'GOOGLE|kan24new' AND c.source = 'SOCIAL_SIGNUP'
                """,
                Integer.class))
        .isEqualTo(2);
  }

  @Test
  void APP03_BR06_googleTrungEmail_tuLienKetVaoTaiKhoanDaCo() throws Exception {
    long id = createUser("kan24link", "kan24link@example.com", "ACTIVE");
    socialLogin("dev:kan24link:kan24link@example.com", "null")
        .andExpect(jsonPath("$.result").value("SUCCESS"))
        .andExpect(jsonPath("$.newAccount").value(false));
    em.flush();
    assertThat(
            jdbc.queryForObject(
                "SELECT count(*) FROM user_identity WHERE user_id = ? AND provider = 'GOOGLE'",
                Integer.class,
                id))
        .isEqualTo(1);
  }

  @Test
  void BR13_thieuMaThietBiThiTuChoi_khongNeDuocNguongTheoThietBi() throws Exception {
    for (String device : new String[] {"{\"platform\":\"ANDROID\"}", "{\"deviceId\":\"  \"}"}) {
      mvc.perform(
              post("/auth/login")
                  .contentType(MediaType.APPLICATION_JSON)
                  .content(
                      """
                      {"identifier":"kan24br13","password":"sai","device":%s,
                       "attestationToken":"valid"}
                      """
                          .formatted(device)))
          .andExpect(status().isBadRequest())
          .andExpect(jsonPath("$.code").value("ERR_VALIDATION"));
    }
  }
}
