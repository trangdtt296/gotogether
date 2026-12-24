package vn.gotogether.auth;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.contains;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.ArgumentMatchers.startsWith;
import static org.mockito.Mockito.after;
import static org.mockito.Mockito.atLeastOnce;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.timeout;
import static org.mockito.Mockito.verify;
import static org.springframework.security.test.web.servlet.setup.SecurityMockMvcConfigurers.springSecurity;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.jayway.jsonpath.JsonPath;
import java.util.concurrent.ThreadLocalRandom;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;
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
import vn.gotogether.support.CommittedTestData;

/**
 * Tiêu chí nghiệm thu phía máy chủ của ADM-24 (xóa tài khoản trên trang công khai). Không chạy
 * trong {@code @Transactional}: email gửi sau khi commit. Dữ liệu có tiền tố riêng, dọn ở {@link
 * #cleanUp()}.
 */
@SpringBootTest
class WebAccountDeletionAcceptanceIntegrationTest {

  private static final String PASSWORD = "Matkhau@123";
  private static final String CODE_SUBJECT = "Mã xác nhận GoTogether: ";

  @Autowired WebApplicationContext context;
  @Autowired JdbcTemplate jdbc;
  @Autowired PasswordEncoder passwordEncoder;
  @MockitoBean AppMailSender mailSender;

  MockMvc mvc;
  CommittedTestData data;
  String prefix;
  String email;
  String ip;

  @BeforeEach
  void setUp() {
    mvc = MockMvcBuilders.webAppContextSetup(context).apply(springSecurity()).build();
    data = new CommittedTestData(jdbc);
    int n = ThreadLocalRandom.current().nextInt(100_000, 999_999);
    prefix = "zta24" + n;
    email = prefix + "@congty.vn";
    ip = "10.98." + (n % 250) + "." + (n / 1000 % 250);
  }

  @AfterEach
  void cleanUp() {
    jdbc.update(
        "DELETE FROM group_member WHERE user_id IN (SELECT id FROM app_user WHERE username LIKE ?)",
        prefix + "%");
    jdbc.update("DELETE FROM player_group WHERE name LIKE ?", prefix + "%");
    jdbc.update("DELETE FROM city WHERE code = ?", cityCode());
    data.deleteByPrefix(prefix);
    data.deleteSecurityEventsByIp(ip);
  }

  /** Mã thành phố tối đa 10 ký tự. */
  private String cityCode() {
    return prefix.substring(1);
  }

  // ---------- Tiêu chí nghiệm thu ----------

  @Test
  void AT_01_ADM24_emailCongTy_nhanMa_xacNhan_choXoa30Ngay() throws Exception {
    long id = user("ACTIVE");
    String session = login();

    sendCode(email).andExpect(status().isOk()).andExpect(jsonPath("$.ttlMinutes").isNumber());
    String token = read(verifyCode(email, mailedCode()).andExpect(status().isOk()), "$.token");
    confirm(token).andExpect(status().isOk()).andExpect(jsonPath("$.purgeAfter").exists());

    assertThat(statusOf(id)).isEqualTo("PENDING_DELETION");
    assertThat(
            jdbc.queryForObject(
                "SELECT source || ':' || status || ':' || (purge_after - requested_at = interval '30 days')"
                    + " FROM account_deletion_request WHERE user_id = ?",
                String.class,
                id))
        .isEqualTo("WEB:PENDING:true");
    // Mọi phiên bị đăng xuất, có email kèm ngày xóa vĩnh viễn
    postJson("/auth/refresh", "{\"refreshToken\":\"%s\"}".formatted(session))
        .andExpect(status().is4xxClientError());
    verify(mailSender, timeout(5000))
        .send(
            eq(email), eq("Yêu cầu xóa tài khoản GoTogether"), contains("xóa vĩnh viễn vào ngày"));
    // Bấm lại vì chưa nhận được kết quả: không tạo yêu cầu thứ hai
    confirm(token).andExpect(status().isOk()).andExpect(jsonPath("$.purgeAfter").exists());
    assertThat(
            jdbc.queryForObject(
                "SELECT count(*) FROM account_deletion_request WHERE user_id = ?",
                Integer.class,
                id))
        .isEqualTo(1);
  }

  @Test
  void AT_02_ADM24_emailKhongCoTaiKhoan_khongGuiEmail_khongLoTaiKhoan() throws Exception {
    // Cùng kết quả, cùng số lần thử còn lại và cùng giới hạn gửi như email có tài khoản
    sendCode(email)
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.ttlMinutes").isNumber())
        .andExpect(jsonPath("$.resendAfterSeconds").isNumber());
    verifyCode(email, "abc")
        .andExpect(status().isBadRequest())
        .andExpect(jsonPath("$.code").value("MSG-04-01"))
        .andExpect(jsonPath("$.params.n").value(4));
    for (int i = 0; i < 4; i++) {
      sendCode(email).andExpect(status().isOk());
    }
    sendCode(email)
        .andExpect(status().isTooManyRequests())
        .andExpect(jsonPath("$.code").value("MSG-04-05"));

    verify(mailSender, after(500).never()).send(anyString(), anyString(), anyString());
  }

  @Test
  void AT_03_ADM24_daYeuCauXoa10NgayTruoc_dangNhapApp_hoiKhoiPhuc() throws Exception {
    long id = user("ACTIVE");
    sendCode(email);
    confirm(read(verifyCode(email, mailedCode()), "$.token")).andExpect(status().isOk());
    jdbc.update(
        "UPDATE account_deletion_request SET requested_at = requested_at - interval '10 days',"
            + " purge_after = purge_after - interval '10 days' WHERE user_id = ?",
        id);

    // App hiện MSG-03-12 khi nhận kết quả này
    loginRequest()
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.result").value("PENDING_DELETION"))
        .andExpect(jsonPath("$.purgeAfter").isString());
  }

  // ---------- Luồng và quy tắc ----------

  @Test
  void luongChinh4_ADM24_tomTatCoTenDangNhapNhomVaTruongNhom() throws Exception {
    long id = user("ACTIVE");
    Long city =
        jdbc.queryForObject(
            "INSERT INTO city (code, name, short_name, created_at)"
                + " VALUES (?, ?, 'ZT', now()) RETURNING id",
            Long.class,
            cityCode(),
            prefix);
    Long group =
        jdbc.queryForObject(
            "INSERT INTO player_group (city_id, name, invite_code, leader_user_id)"
                + " VALUES (?, ?, ?, ?) RETURNING id",
            Long.class,
            city,
            prefix,
            prefix.substring(prefix.length() - 6),
            id);
    jdbc.update(
        "INSERT INTO group_member (group_id, user_id, city_id, role) VALUES (?, ?, ?, 'LEADER')",
        group,
        id,
        city);

    sendCode(email);
    verifyCode(email, mailedCode())
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.username").value(prefix))
        .andExpect(jsonPath("$.groups[0].name").value(prefix))
        .andExpect(jsonPath("$.groups[0].leader").value(true))
        .andExpect(jsonPath("$.purgeAfter").doesNotExist());
  }

  @Test
  void E2_ADM24_dangChoXoa_traNgayXoa_khongCapPhien() throws Exception {
    long id = user("PENDING_DELETION");
    jdbc.update(
        "INSERT INTO account_deletion_request (user_id, email_normalized, source, purge_after)"
            + " VALUES (?, ?, 'APP', now() + interval '20 days')",
        id,
        email);
    sendCode(email);
    verifyCode(email, mailedCode())
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.purgeAfter").exists())
        .andExpect(jsonPath("$.token").doesNotExist());
  }

  @Test
  void ADM24_taiKhoanBiKhoa_khongXoaDuocDeThoatKhoa() throws Exception {
    long id = user("LOCKED");
    sendCode(email).andExpect(status().isOk());
    verifyCode(email, mailedCode())
        .andExpect(status().isForbidden())
        .andExpect(jsonPath("$.code").value("MSG-01-05"));
    assertThat(statusOf(id)).isEqualTo("LOCKED");
  }

  @Test
  void ADM24_biKhoaSauKhiNhapMa_khongXoaDuoc() throws Exception {
    long id = user("ACTIVE");
    sendCode(email);
    String token = read(verifyCode(email, mailedCode()), "$.token");
    jdbc.update("UPDATE app_user SET status = 'LOCKED' WHERE id = ?", id);
    confirm(token).andExpect(status().isForbidden());
    assertThat(statusOf(id)).isEqualTo("LOCKED");
  }

  @Test
  void ADM24_phienHetHanHoacSai_traMsgA24_03() throws Exception {
    long id = user("ACTIVE");
    confirm("khong-co").andExpect(status().isGone());
    sendCode(email);
    String token = read(verifyCode(email, mailedCode()), "$.token");
    jdbc.update(
        "UPDATE verification_session SET expires_at = now() - interval '1 second'"
            + " WHERE user_id = ?",
        id);
    confirm(token).andExpect(status().isGone()).andExpect(jsonPath("$.code").value("MSG-A24-03"));
    assertThat(statusOf(id)).isEqualTo("ACTIVE");
  }

  @Test
  void V_01_ADM24_emailTrongHoacSaiDang() throws Exception {
    sendCode(" ")
        .andExpect(status().isBadRequest())
        .andExpect(jsonPath("$.code").value("MSG-48-01"));
    sendCode("khong-phai-email")
        .andExpect(status().isBadRequest())
        .andExpect(jsonPath("$.code").value("MSG-48-02"));
    verify(mailSender, never()).send(anyString(), anyString(), anyString());
  }

  // ---------- Dữ liệu và gọi API ----------

  private long user(String status) {
    return jdbc.queryForObject(
        """
        INSERT INTO app_user (username, email, email_normalized, password_hash, status)
        VALUES (?, ?, ?, ?, ?) RETURNING id
        """,
        Long.class,
        prefix,
        email,
        email,
        passwordEncoder.encode(PASSWORD),
        status);
  }

  private String statusOf(long id) {
    return jdbc.queryForObject("SELECT status FROM app_user WHERE id = ?", String.class, id);
  }

  private ResultActions sendCode(String address) throws Exception {
    return postJson("/public/account-deletion/code", "{\"email\":\"%s\"}".formatted(address));
  }

  private ResultActions verifyCode(String address, String code) throws Exception {
    return postJson(
        "/public/account-deletion/verify",
        "{\"email\":\"%s\",\"code\":\"%s\"}".formatted(address, code));
  }

  private ResultActions confirm(String token) throws Exception {
    return postJson("/public/account-deletion/confirm", "{\"token\":\"%s\"}".formatted(token));
  }

  private String mailedCode() {
    ArgumentCaptor<String> subject = ArgumentCaptor.forClass(String.class);
    verify(mailSender, timeout(5000).atLeastOnce())
        .send(eq(email), startsWith(CODE_SUBJECT), anyString());
    verify(mailSender, atLeastOnce()).send(eq(email), subject.capture(), anyString());
    return subject.getValue().substring(CODE_SUBJECT.length());
  }

  private ResultActions loginRequest() throws Exception {
    return postJson(
        "/auth/login",
        """
        {"identifier":"%s","password":"%s","restoreAccount":false,
         "device":{"deviceId":"%s","deviceName":"Pixel","platform":"ANDROID"},
         "attestationToken":"valid"}
        """
            .formatted(email, PASSWORD, prefix));
  }

  private String login() throws Exception {
    return read(loginRequest().andExpect(status().isOk()), "$.tokens.refreshToken");
  }

  private static String read(ResultActions result, String path) throws Exception {
    return JsonPath.read(result.andReturn().getResponse().getContentAsString(), path);
  }

  private ResultActions postJson(String path, String body) throws Exception {
    return mvc.perform(
        post(path)
            .with(
                r -> {
                  r.setRemoteAddr(ip);
                  return r;
                })
            .contentType(MediaType.APPLICATION_JSON)
            .content(body));
  }
}
