package vn.gotogether.auth;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.atLeastOnce;
import static org.mockito.Mockito.doThrow;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.timeout;
import static org.mockito.Mockito.verify;
import static org.springframework.security.test.web.servlet.setup.SecurityMockMvcConfigurers.springSecurity;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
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
import org.springframework.mail.MailSendException;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.web.context.WebApplicationContext;
import vn.gotogether.shared.mail.AppMailSender;
import vn.gotogether.support.CommittedTestData;

/**
 * Tiêu chí nghiệm thu phía máy chủ của APP-48 (quên mật khẩu), APP-50 (đặt mật khẩu mới), APP-51
 * (đổi mật khẩu) và APP-42 (liên kết Google, xóa tài khoản). Chạy thật qua API và database dùng
 * chung {@code gotogether_dev}. Không chạy trong {@code @Transactional}: email thông báo gửi sau
 * khi commit. Mỗi test dùng email / IP / thiết bị riêng có tiền tố {@code zth7…}, dọn ở {@link
 * #cleanUp()}. Tham số ADM-22 dùng giá trị mặc định (sai tối đa 5 lần, khóa 15 phút).
 */
@SpringBootTest
class PasswordAccountAcceptanceIntegrationTest {

  private static final String PASSWORD = "Matkhau@123";
  private static final String FRESH = "Moi@Matkhau456";
  private static final String CHANGED_SUBJECT = "Mật khẩu GoTogether của bạn vừa được thay đổi";
  private static final String DELETION_SUBJECT = "Yêu cầu xóa tài khoản GoTogether";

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
    prefix = "zth7" + n;
    email = prefix + "@example.com";
    ip = "10.97." + (n % 250) + "." + (n / 1000 % 250);
  }

  @AfterEach
  void cleanUp() {
    data.deleteByPrefix(prefix);
    data.deleteSecurityEventsByIp(ip);
  }

  // ---------- Dữ liệu và gọi API ----------

  private long createUser(String password, String status) {
    return jdbc.queryForObject(
        """
        INSERT INTO app_user (username, email, email_normalized, password_hash, status)
        VALUES (?, ?, ?, ?, ?) RETURNING id
        """,
        Long.class,
        password == null ? null : prefix + "_u",
        email,
        email,
        password == null ? null : passwordEncoder.encode(password),
        status);
  }

  private void linkGoogle(long userId) {
    jdbc.update(
        "INSERT INTO user_identity (user_id, provider, provider_subject) VALUES (?, 'GOOGLE', ?)",
        userId,
        "GOOGLE|" + prefix);
  }

  private static String device(String id) {
    return """
        {"deviceId":"%s","deviceName":"Pixel","platform":"ANDROID"}"""
        .formatted(id);
  }

  private ResultActions postJson(String path, String body, String token) throws Exception {
    var request =
        post(path)
            .with(
                r -> {
                  r.setRemoteAddr(ip);
                  return r;
                })
            .contentType(MediaType.APPLICATION_JSON)
            .content(body);
    if (token != null) {
      request.header("Authorization", "Bearer " + token);
    }
    return mvc.perform(request);
  }

  /** Đăng nhập bằng mật khẩu trên một thiết bị, trả access token. */
  private String[] login(String deviceName, String password) throws Exception {
    String body =
        postJson(
                "/auth/login",
                """
                {"identifier":"%s","password":"%s","restoreAccount":false,
                 "device":%s,"attestationToken":"valid"}
                """
                    .formatted(email, password, device(prefix + "-" + deviceName)),
                null)
            .andExpect(status().isOk())
            .andReturn()
            .getResponse()
            .getContentAsString();
    return new String[] {
      JsonPath.read(body, "$.tokens.accessToken"), JsonPath.read(body, "$.tokens.refreshToken")
    };
  }

  private ResultActions forgot(String address) throws Exception {
    return postJson(
        "/auth/password/forgot",
        """
        {"email":"%s","device":%s}"""
            .formatted(address, device(prefix + "-forgot")),
        null);
  }

  private String lastCode() {
    ArgumentCaptor<String> subject = ArgumentCaptor.forClass(String.class);
    verify(mailSender, atLeastOnce()).send(anyString(), subject.capture(), anyString());
    String s = subject.getValue();
    return s.substring(s.length() - 6);
  }

  /** Quên mật khẩu → nhập đúng mã (APP-04 luồng 2) → token phiên đặt lại. */
  private String resetToken() throws Exception {
    forgot(email).andExpect(status().isOk());
    String body =
        postJson(
                "/auth/otp/verify",
                """
                {"email":"%s","flow":"RESET_PASSWORD","code":"%s"}"""
                    .formatted(email, lastCode()),
                null)
            .andExpect(status().isOk())
            .andReturn()
            .getResponse()
            .getContentAsString();
    return JsonPath.read(body, "$.verificationToken");
  }

  private ResultActions reset(String token, String password) throws Exception {
    return postJson(
        "/auth/password/reset",
        """
        {"resetToken":"%s","password":"%s","device":%s}"""
            .formatted(token, password, device(prefix + "-reset")),
        null);
  }

  private ResultActions change(String token, String current, String fresh) throws Exception {
    return postJson(
        "/app/me/password",
        """
        {"currentPassword":"%s","newPassword":"%s","device":%s}"""
            .formatted(current, fresh, device(prefix + "-a")),
        token);
  }

  private ResultActions deleteAccount(String token, String credentials) throws Exception {
    return postJson(
        "/app/me/deletion",
        """
        {%s"device":%s}"""
            .formatted(credentials, device(prefix + "-a")),
        token);
  }

  private int activeSessions(long userId) {
    return jdbc.queryForObject(
        "SELECT count(*) FROM user_session WHERE user_id = ? AND revoked_at IS NULL",
        Integer.class,
        userId);
  }

  private String hash(long userId) {
    return jdbc.queryForObject(
        "SELECT password_hash FROM app_user WHERE id = ?", String.class, userId);
  }

  private String userStatus(long userId) {
    return jdbc.queryForObject("SELECT status FROM app_user WHERE id = ?", String.class, userId);
  }

  private void verifyMailSent(String subject) {
    verify(mailSender, timeout(5000)).send(eq(email), eq(subject), anyString());
  }

  private void verifyNoMail(String subject) {
    verify(mailSender, never()).send(anyString(), eq(subject), anyString());
  }

  // ---------- APP-48 ----------

  @Test
  void AT_06_07_APP48_emailVietHoaCoKhoangTrang_timDuocTaiKhoan_matKhauVaPhienKhongDoi()
      throws Exception {
    long id = createUser(PASSWORD, "ACTIVE");
    login("a", PASSWORD);
    login("b", PASSWORD);
    String before = hash(id);

    forgot("  " + email.toUpperCase() + " ")
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.resendAvailableAt").isString());

    assertThat(lastCode()).matches("\\d{6}");
    assertThat(hash(id)).isEqualTo(before);
    assertThat(activeSessions(id)).isEqualTo(2);
  }

  @Test
  void AT_08_APP48_emailChuaDangKy_msg48_03_khongGuiMa() throws Exception {
    forgot(prefix + "-khong-co@example.com").andExpect(jsonPath("$.code").value("MSG-48-03"));

    verify(mailSender, never()).send(anyString(), anyString(), anyString());
  }

  @Test
  void AT_09_10_APP48_moiLanGuiThanhCongTinhVaoGioiHan_lanThu6_msg48_04() throws Exception {
    createUser(PASSWORD, "ACTIVE");
    forgot(email).andExpect(status().isOk());
    for (int minutesAgo : new int[] {50, 40, 30, 20}) {
      jdbc.update(
          """
          INSERT INTO email_otp (email_normalized, purpose, code_hash, sent_at, expires_at,
                                 terms_version_id, sensitive_version_id, consented_at)
          SELECT email_normalized, purpose, code_hash, now() - make_interval(mins => ?),
                 now() - make_interval(mins => ?) + interval '5 minutes',
                 terms_version_id, sensitive_version_id, consented_at
            FROM email_otp WHERE email_normalized = ? LIMIT 1
          """,
          minutesAgo,
          minutesAgo,
          email);
    }

    forgot(email)
        .andExpect(status().isTooManyRequests())
        .andExpect(jsonPath("$.code").value("MSG-48-04"))
        .andExpect(jsonPath("$.params['số phút']").value(10));
  }

  @Test
  void AT_11_APP48_taiKhoanBiKhoaViPham_msg01_05_khongGuiMa() throws Exception {
    createUser(PASSWORD, "LOCKED");

    forgot(email)
        .andExpect(status().isForbidden())
        .andExpect(jsonPath("$.code").value("MSG-01-05"));

    verify(mailSender, never()).send(anyString(), anyString(), anyString());
  }

  @Test
  void AT_12_APP48_khoaTamViSaiMatKhau_vanGuiMaDuoc_datLaiXongThiGoKhoa() throws Exception {
    long id = createUser(PASSWORD, "ACTIVE");
    jdbc.update(
        """
        UPDATE app_user SET failed_password_count = 5,
               password_locked_until = now() + interval '10 minutes' WHERE id = ?
        """,
        id);

    String token = resetToken();
    reset(token, FRESH).andExpect(status().isOk());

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
  void AT_13_APP48_taiKhoanChiDangNhapGoogle_vanGuiMa_datMatKhauXongCoMatKhau() throws Exception {
    long id = createUser(null, "ACTIVE");
    linkGoogle(id);

    String token = resetToken();
    reset(token, FRESH)
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.passwordCreated").value(true));

    assertThat(passwordEncoder.matches(FRESH, hash(id))).isTrue();
    assertThat(
            jdbc.queryForObject(
                "SELECT count(*) FROM user_identity WHERE user_id = ?", Integer.class, id))
        .isEqualTo(1);
  }

  @Test
  void AT_14_APP48_dichVuEmailLoi_msg48_07_lanLoiKhongTinhVaoGioiHan() throws Exception {
    createUser(PASSWORD, "ACTIVE");
    doThrow(new MailSendException("smtp down"))
        .when(mailSender)
        .send(anyString(), anyString(), anyString());

    forgot(email)
        .andExpect(status().isServiceUnavailable())
        .andExpect(jsonPath("$.code").value("MSG-48-07"));

    assertThat(
            jdbc.queryForObject(
                "SELECT count(*) FROM email_otp WHERE email_normalized = ?", Integer.class, email))
        .isZero();
  }

  // ---------- APP-50 ----------

  @Test
  void AT_07_APP50_trungMatKhauHienTai_msg50_04_matKhauVaPhienDatLaiGiuNguyen() throws Exception {
    long id = createUser(PASSWORD, "ACTIVE");
    String before = hash(id);
    String token = resetToken();

    reset(token, PASSWORD)
        .andExpect(status().isConflict())
        .andExpect(jsonPath("$.code").value("MSG-50-04"));

    assertThat(hash(id)).isEqualTo(before);
    // Phiên đặt lại chưa bị dùng: đổi sang mật khẩu khác vẫn được
    reset(token, FRESH).andExpect(status().isOk());
  }

  @Test
  void AT_08_APP50_taiKhoanChuaCoMatKhau_luuMatKhauBatKyHopLe() throws Exception {
    long id = createUser(null, "ACTIVE");
    linkGoogle(id);

    reset(resetToken(), PASSWORD).andExpect(status().isOk());

    assertThat(passwordEncoder.matches(PASSWORD, hash(id))).isTrue();
  }

  @Test
  void AT_09_APP50_luuThanhCong_bamMoiThietBiDangXuat_huyPhien_guiEmail() throws Exception {
    long id = createUser(PASSWORD, "ACTIVE");
    login("a", PASSWORD);
    login("b", PASSWORD);
    jdbc.update("UPDATE app_user SET failed_password_count = 3 WHERE id = ?", id);
    String token = resetToken();

    reset(token, FRESH)
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.passwordCreated").value(false));

    assertThat(passwordEncoder.matches(FRESH, hash(id))).isTrue();
    assertThat(hash(id)).isNotEqualTo(FRESH);
    assertThat(activeSessions(id)).isZero();
    assertThat(
            jdbc.queryForObject(
                "SELECT failed_password_count FROM app_user WHERE id = ?", Integer.class, id))
        .isZero();
    verifyMailSent(CHANGED_SUBJECT);
    // Phiên đặt lại đã dùng
    reset(token, "Khac@Matkhau789").andExpect(jsonPath("$.code").value("MSG-50-05"));
  }

  @Test
  void AT_10_APP50_datMatKhauLanDau_khongThietBiNaoBiDangXuat_vanGuiEmail() throws Exception {
    long id = createUser(null, "ACTIVE");
    linkGoogle(id);
    googleOnlySession();

    reset(resetToken(), FRESH).andExpect(jsonPath("$.passwordCreated").value(true));

    assertThat(activeSessions(id)).isEqualTo(1);
    verifyMailSent(CHANGED_SUBJECT);
  }

  @Test
  void AT_11_APP50_emailThongBaoGuiLoi_viecDoiMatKhauVanGiu() throws Exception {
    long id = createUser(PASSWORD, "ACTIVE");
    String token = resetToken();
    doThrow(new MailSendException("smtp down"))
        .when(mailSender)
        .send(anyString(), eq(CHANGED_SUBJECT), anyString());

    reset(token, FRESH).andExpect(status().isOk());

    assertThat(passwordEncoder.matches(FRESH, hash(id))).isTrue();
  }

  @Test
  void AT_13_APP50_phienDatLaiQua10Phut_msg50_05_matKhauKhongDoi() throws Exception {
    long id = createUser(PASSWORD, "ACTIVE");
    String before = hash(id);
    String token = resetToken();
    jdbc.update(
        "UPDATE verification_session SET expires_at = now() - interval '1 minute' WHERE email_normalized = ?",
        email);

    reset(token, FRESH)
        .andExpect(status().isGone())
        .andExpect(jsonPath("$.code").value("MSG-50-05"));

    assertThat(hash(id)).isEqualTo(before);
  }

  @Test
  void AT_15_APP50_huyPhienDatLai_matKhauCuGiuNguyen_phienKhongDungDuoc() throws Exception {
    long id = createUser(PASSWORD, "ACTIVE");
    String before = hash(id);
    String token = resetToken();

    postJson(
            "/auth/password/reset/cancel",
            """
            {"resetToken":"%s"}"""
                .formatted(token),
            null)
        .andExpect(status().isNoContent());

    reset(token, FRESH).andExpect(jsonPath("$.code").value("MSG-50-05"));
    assertThat(hash(id)).isEqualTo(before);
  }

  @Test
  void AT_20_APP50_dungLaiPhienDatLai_biTuChoi_phienChiDungMotLan() throws Exception {
    long id = createUser(PASSWORD, "ACTIVE");
    String token = resetToken();
    reset(token, FRESH).andExpect(status().isOk());
    String saved = hash(id);

    reset(token, "Khac@Matkhau789")
        .andExpect(status().isGone())
        .andExpect(jsonPath("$.code").value("MSG-50-05"));

    assertThat(hash(id)).isEqualTo(saved);
  }

  // ---------- APP-51 ----------

  @Test
  void AT_02_APP51_taiKhoanChuaCoMatKhau_doiMatKhauBiTuChoi() throws Exception {
    long id = createUser(null, "ACTIVE");
    linkGoogle(id);

    change(googleOnlySession(), "x", FRESH).andExpect(status().isConflict());

    assertThat(hash(id)).isNull();
  }

  @Test
  void AT_09_10_11_APP51_saiMatKhauHienTai_demChung_lan5KhoaTam_dungMatKhauVanBiTuChoi()
      throws Exception {
    long id = createUser(PASSWORD, "ACTIVE");
    String[] a = login("a", PASSWORD);

    for (int remaining = 4; remaining >= 1; remaining--) {
      change(a[0], "Sai@Matkhau1", FRESH)
          .andExpect(jsonPath("$.code").value("MSG-51-03"))
          .andExpect(jsonPath("$.params.n").value(remaining));
    }
    change(a[0], "Sai@Matkhau1", FRESH)
        .andExpect(status().isLocked())
        .andExpect(jsonPath("$.code").value("MSG-51-04"))
        .andExpect(jsonPath("$.params['số lần tối đa']").value(5))
        .andExpect(jsonPath("$.params['số phút']").value(15));

    // AT-11: đang khóa tạm, nhập đúng vẫn bị từ chối; thiết bị đang dùng không bị đăng xuất
    change(a[0], PASSWORD, FRESH)
        .andExpect(status().isLocked())
        .andExpect(jsonPath("$.code").value("MSG-51-04"));
    assertThat(activeSessions(id)).isEqualTo(1);
    assertThat(passwordEncoder.matches(PASSWORD, hash(id))).isTrue();
  }

  @Test
  void AT_12_APP51_doiThanhCong_huyPhienThietBiKhac_capPhienMoi_demVe0_guiEmail() throws Exception {
    long id = createUser(PASSWORD, "ACTIVE");
    String[] a = login("a", PASSWORD);
    String[] b = login("b", PASSWORD);
    jdbc.update("UPDATE app_user SET failed_password_count = 2 WHERE id = ?", id);

    String body =
        change(a[0], PASSWORD, FRESH)
            .andExpect(status().isOk())
            .andReturn()
            .getResponse()
            .getContentAsString();
    String newAccess = JsonPath.read(body, "$.accessToken");

    assertThat(passwordEncoder.matches(FRESH, hash(id))).isTrue();
    assertThat(
            jdbc.queryForObject(
                "SELECT failed_password_count FROM app_user WHERE id = ?", Integer.class, id))
        .isZero();
    assertThat(activeSessions(id)).isEqualTo(1);
    mvc.perform(get("/app/me/account").header("Authorization", "Bearer " + b[0]))
        .andExpect(status().isUnauthorized());
    mvc.perform(get("/app/me/account").header("Authorization", "Bearer " + newAccess))
        .andExpect(status().isOk());
    verifyMailSent(CHANGED_SUBJECT);
  }

  @Test
  void AT_13_APP51_matKhauMoiGiongMatKhauHienTai_msg51_05() throws Exception {
    long id = createUser(PASSWORD, "ACTIVE");
    String[] a = login("a", PASSWORD);

    change(a[0], PASSWORD, PASSWORD)
        .andExpect(status().isConflict())
        .andExpect(jsonPath("$.code").value("MSG-51-05"));

    assertThat(passwordEncoder.matches(PASSWORD, hash(id))).isTrue();
    verifyNoMail(CHANGED_SUBJECT);
  }

  // ---------- APP-42 ----------

  @Test
  void AT_09_APP42_googleLaCachDangNhapDuyNhat_huyLienKetBiTuChoi_lienKetGiuNguyen()
      throws Exception {
    long id = createUser(null, "ACTIVE");
    linkGoogle(id);
    String token = googleOnlySession();

    mvc.perform(delete("/app/me/identities/google").header("Authorization", "Bearer " + token))
        .andExpect(status().isConflict())
        .andExpect(jsonPath("$.code").value("MSG-42-07"));

    assertThat(
            jdbc.queryForObject(
                "SELECT count(*) FROM user_identity WHERE user_id = ?", Integer.class, id))
        .isEqualTo(1);
  }

  @Test
  void AT_19_APP42_xoaBangMatKhau_choXoa30Ngay_dangXuatMoiThietBi_guiEmail() throws Exception {
    long id = createUser(PASSWORD, "ACTIVE");
    String[] a = login("a", PASSWORD);
    login("b", PASSWORD);

    deleteAccount(a[0], "\"password\":\"%s\",".formatted(PASSWORD))
        .andExpect(status().isNoContent());

    assertThat(userStatus(id)).isEqualTo("PENDING_DELETION");
    assertThat(activeSessions(id)).isZero();
    verifyMailSent(DELETION_SUBJECT);
  }

  @Test
  void AT_21_APP42_saiMatKhau_msg42_12_conNLanThu_taiKhoanGiuNguyen() throws Exception {
    long id = createUser(PASSWORD, "ACTIVE");
    String[] a = login("a", PASSWORD);

    deleteAccount(a[0], "\"password\":\"Sai@Matkhau1\",")
        .andExpect(jsonPath("$.code").value("MSG-42-12"))
        .andExpect(jsonPath("$.params.n").value(4));
    // Ô trống không tính là lần sai
    deleteAccount(a[0], "\"password\":\"\",")
        .andExpect(jsonPath("$.code").value("MSG-42-12"))
        .andExpect(jsonPath("$.params.n").value(4));

    assertThat(userStatus(id)).isEqualTo("ACTIVE");
  }

  @Test
  void AT_23_APP42_chuaXacThucLai_goiXoaTrucTiep_biTuChoi() throws Exception {
    long id = createUser(PASSWORD, "ACTIVE");
    String[] a = login("a", PASSWORD);

    deleteAccount(a[0], "").andExpect(status().is4xxClientError());

    assertThat(userStatus(id)).isEqualTo("ACTIVE");
    assertThat(activeSessions(id)).isEqualTo(1);
  }

  @Test
  void AT_24_APP42_emailXacNhanXoaGuiLoi_yeuCauXoaVanGiu() throws Exception {
    long id = createUser(PASSWORD, "ACTIVE");
    String[] a = login("a", PASSWORD);
    doThrow(new MailSendException("smtp down"))
        .when(mailSender)
        .send(anyString(), eq(DELETION_SUBJECT), anyString());

    deleteAccount(a[0], "\"password\":\"%s\",".formatted(PASSWORD))
        .andExpect(status().isNoContent());

    assertThat(userStatus(id)).isEqualTo("PENDING_DELETION");
  }

  /** Đăng nhập Google (token giả của môi trường test) cho tài khoản chưa có mật khẩu. */
  private String googleOnlySession() throws Exception {
    String body =
        postJson(
                "/auth/login/social",
                """
                {"provider":"GOOGLE","idToken":"dev:%s:%s","consentDocumentIds":null,
                 "device":%s,"attestationToken":"valid"}
                """
                    .formatted(prefix, email, device(prefix + "-a")),
                null)
            .andExpect(status().isOk())
            .andReturn()
            .getResponse()
            .getContentAsString();
    return JsonPath.read(body, "$.tokens.accessToken");
  }
}
