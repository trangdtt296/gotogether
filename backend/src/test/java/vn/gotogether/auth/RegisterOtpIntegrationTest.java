package vn.gotogether.auth;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.atLeastOnce;
import static org.mockito.Mockito.doNothing;
import static org.mockito.Mockito.doThrow;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.springframework.security.test.web.servlet.setup.SecurityMockMvcConfigurers.springSecurity;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.jayway.jsonpath.JsonPath;
import java.util.ArrayList;
import java.util.List;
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
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.web.context.WebApplicationContext;
import vn.gotogether.shared.mail.AppMailSender;
import vn.gotogether.support.CommittedTestData;

/**
 * Tiêu chí nghiệm thu APP-04 (OTP, luồng 1 đăng ký) và APP-52 (đăng ký bước 2), cùng các quy tắc
 * chính của APP-49 (APP-49 chưa có mục tiêu chí nghiệm thu, test theo mã V / BR). Chạy thật qua API
 * và database dùng chung {@code gotogether_dev}.
 *
 * <p>Không chạy trong {@code @Transactional}: lần gửi mã lỗi phải được rollback thật (AT-01 của
 * APP-04). Mỗi test dùng email / tên / IP / thiết bị riêng có tiền tố {@code zth5…}; dữ liệu được
 * dọn ở {@link #cleanUp()}. Tham số ADM-22 dùng giá trị mặc định (mã 6 số, 5 phút, sai tối đa 5
 * lần, gửi tối đa 5 lần / 60 phút, phiên đăng ký 30 phút).
 */
@SpringBootTest
class RegisterOtpIntegrationTest {

  private static final String PASSWORD = "Matkhau@123";

  @Autowired WebApplicationContext context;
  @Autowired JdbcTemplate jdbc;
  @MockitoBean AppMailSender mailSender;

  MockMvc mvc;
  CommittedTestData data;
  String prefix;
  String email;
  String ip;
  String deviceId;
  final List<Long> insertedDocuments = new ArrayList<>();

  @BeforeEach
  void setUp() {
    mvc = MockMvcBuilders.webAppContextSetup(context).apply(springSecurity()).build();
    data = new CommittedTestData(jdbc);
    int n = ThreadLocalRandom.current().nextInt(100_000, 999_999);
    prefix = "zth5" + n;
    email = prefix + "@example.com";
    ip = "10.85." + (n % 250) + "." + (n / 1000 % 250);
    deviceId = prefix + "-device";
    ensureLegalDocument("TERMS_PRIVACY");
    ensureLegalDocument("SENSITIVE_DATA");
  }

  @AfterEach
  void cleanUp() {
    data.deleteByPrefix(prefix);
    data.deleteSecurityEventsByIp(ip);
    for (Long id : insertedDocuments) {
      jdbc.update("DELETE FROM legal_document_version WHERE id = ?", id);
    }
  }

  /** Database của CI chỉ có dữ liệu nền (không có dev-seed): thêm văn bản tạm nếu chưa có. */
  private void ensureLegalDocument(String type) {
    Integer current =
        jdbc.queryForObject(
            "SELECT count(*) FROM legal_document_version WHERE doc_type = ? AND effective_at <= now()",
            Integer.class,
            type);
    if (current != null && current > 0) {
      return;
    }
    insertedDocuments.add(
        jdbc.queryForObject(
            """
            INSERT INTO legal_document_version (doc_type, version_no, content, effective_at)
            VALUES (?, 1, 'test', now() - interval '1 day') RETURNING id
            """,
            Long.class,
            type));
  }

  // ---------- Gọi API ----------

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

  private String device() {
    return """
        {"deviceId":"%s","deviceName":"Pixel","platform":"ANDROID"}"""
        .formatted(deviceId);
  }

  private ResultActions registerEmail(String address) throws Exception {
    return postJson(
        "/auth/register/email",
        """
        {"email":"%s","acceptTerms":true,"acceptSensitiveData":true,"device":%s}
        """
            .formatted(address, device()));
  }

  private ResultActions verifyOtp(String code) throws Exception {
    return verifyOtp("REGISTER", code);
  }

  private ResultActions verifyOtp(String flow, String code) throws Exception {
    return postJson(
        "/auth/otp/verify",
        """
        {"email":"%s","flow":"%s","code":"%s"}
        """
            .formatted(email, flow, code));
  }

  private ResultActions forgotPassword() throws Exception {
    return postJson(
        "/auth/password/forgot",
        """
        {"email":"%s","device":%s}
        """
            .formatted(email, device()));
  }

  private ResultActions resend() throws Exception {
    return postJson(
        "/auth/otp/resend",
        """
        {"email":"%s","flow":"REGISTER","device":%s}
        """
            .formatted(email, device()));
  }

  private ResultActions complete(String token, String username) throws Exception {
    return postJson(
        "/auth/register/complete",
        """
        {"verificationToken":"%s","username":"%s","password":"%s","device":%s}
        """
            .formatted(token, username, PASSWORD, device()));
  }

  /** Mã OTP trong email gửi gần nhất (tiêu đề kết thúc bằng mã 6 số, BR-08 của APP-04). */
  private String lastCode() {
    ArgumentCaptor<String> subject = ArgumentCaptor.forClass(String.class);
    verify(mailSender, atLeastOnce()).send(anyString(), subject.capture(), anyString());
    String s = subject.getValue();
    return s.substring(s.length() - 6);
  }

  private static String wrong(String code) {
    return String.format("%06d", (Integer.parseInt(code) + 1) % 1_000_000);
  }

  /** Bước 1 + nhập đúng mã: trả token phiên đăng ký để sang APP-52. */
  private String verifiedRegistration() throws Exception {
    registerEmail(email).andExpect(status().isOk());
    String body =
        verifyOtp(lastCode())
            .andExpect(status().isOk())
            .andReturn()
            .getResponse()
            .getContentAsString();
    return JsonPath.read(body, "$.verificationToken");
  }

  private int count(String sql, Object... args) {
    return jdbc.queryForObject(sql, Integer.class, args);
  }

  private int verificationSessions() {
    return count("SELECT count(*) FROM verification_session WHERE email_normalized = ?", email);
  }

  /** Thời hạn (phút) của phiên cấp sau khi nhập đúng mã. */
  private int sessionMinutes(String purpose) {
    return count(
        """
        SELECT round(extract(epoch FROM expires_at - created_at) / 60)::int
          FROM verification_session WHERE email_normalized = ? AND purpose = ?
        """,
        email,
        purpose);
  }

  private void insertAccount(String status) {
    jdbc.update(
        "INSERT INTO app_user (username, email, email_normalized, status) VALUES (?, ?, ?, ?)",
        prefix + "_acc",
        email,
        email,
        status);
  }

  /** Các mã đã gửi cho email khác, cùng thiết bị hoặc cùng IP ({@code column}). */
  private void insertSentCodes(int times, String column, String value) {
    for (int i = 0; i < times; i++) {
      jdbc.update(
          """
          INSERT INTO email_otp (email_normalized, purpose, code_hash, sent_at, expires_at, %s)
          VALUES (?, 'RESET_PASSWORD', 'x', now(), now(), ?)
          """
              .formatted(column),
          prefix + "-other" + i + "@example.com",
          value);
    }
  }

  /** BR-08: tiêu đề kèm mã; thân có mã, thời hạn, lời nhắc không chia sẻ và câu bỏ qua. */
  private void assertLastMail(String subjectPrefix) {
    ArgumentCaptor<String> subject = ArgumentCaptor.forClass(String.class);
    ArgumentCaptor<String> body = ArgumentCaptor.forClass(String.class);
    verify(mailSender, atLeastOnce()).send(anyString(), subject.capture(), body.capture());
    String code = lastCode();
    assertThat(subject.getValue()).isEqualTo(subjectPrefix + code);
    assertThat(body.getValue())
        .contains(
            code,
            "hiệu lực trong 5 phút",
            "Không chia sẻ mã này cho bất kỳ ai",
            "Nếu bạn không yêu cầu, hãy bỏ qua email này.");
  }

  private int accountsWithEmail() {
    return count("SELECT count(*) FROM app_user WHERE email_normalized = ?", email);
  }

  // ---------- APP-49 ----------

  @Test
  void AT_02_APP49_bienTheGmailCuaEmailDaCoTaiKhoan_msg49_06_khongGuiMa() throws Exception {
    jdbc.update(
        "INSERT INTO app_user (username, email, email_normalized, status) VALUES (?, ?, ?, 'ACTIVE')",
        prefix + "_old",
        prefix + "@gmail.com",
        prefix + "@gmail.com");

    registerEmail(prefix.substring(0, 3) + "." + prefix.substring(3) + "+go@googlemail.com")
        .andExpect(status().isConflict())
        .andExpect(jsonPath("$.code").value("MSG-49-06"));
    verify(mailSender, never()).send(anyString(), anyString(), anyString());
  }

  @Test
  void AT_04_APP49_yeuCauThieuDongY_biTuChoi_khongGuiMa() throws Exception {
    postJson(
            "/auth/register/email",
            """
            {"email":"%s","acceptTerms":true,"acceptSensitiveData":false,"device":%s}
            """
                .formatted(email, device()))
        .andExpect(status().is4xxClientError())
        .andExpect(jsonPath("$.code").value("MSG-49-12"));
    verify(mailSender, never()).send(anyString(), anyString(), anyString());
    assertThat(accountsWithEmail()).isZero();
  }

  @Test
  void AT_05_APP49_guiMaXongChiCoPhienXacThuc_maDaMaHoa_chuaCoTaiKhoan() throws Exception {
    registerEmail(email).andExpect(status().isOk());

    // Phiên xác thực email ở bước này là dòng email_otp: mã đã băm, kèm phiên bản điều khoản
    var sent = jdbc.queryForMap("SELECT * FROM email_otp WHERE email_normalized = ?", email);
    assertThat(sent.get("code_hash")).isNotEqualTo(lastCode());
    assertThat(sent.get("terms_version_id")).isNotNull();
    assertThat(sent.get("sensitive_version_id")).isNotNull();
    assertThat(accountsWithEmail()).isZero();
  }

  // ---------- APP-04 ----------

  @Test
  void AT_01_APP04_guiMaLanThu6Trong60Phut_msg04_05_lanGuiLoiKhongTinh() throws Exception {
    registerEmail(email).andExpect(status().isOk());

    // E7: dịch vụ email lỗi thì MSG-04-09 và lần này không tính vào giới hạn
    doThrow(new MailSendException("smtp down"))
        .doNothing()
        .when(mailSender)
        .send(anyString(), anyString(), anyString());
    resend()
        .andExpect(status().isServiceUnavailable())
        .andExpect(jsonPath("$.code").value("MSG-04-09"));
    assertThat(count("SELECT count(*) FROM email_otp WHERE email_normalized = ?", email))
        .isEqualTo(1);

    // Thêm 4 lần gửi thành công cũ hơn: tổng 5 lần trong 60 phút, cũ nhất cách đây 50 phút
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

    doNothing().when(mailSender).send(anyString(), anyString(), anyString());
    resend()
        .andExpect(status().isTooManyRequests())
        .andExpect(jsonPath("$.code").value("MSG-04-05"))
        // Chờ tới khi lần gửi cũ nhất (50 phút trước) ra khỏi cửa sổ 60 phút
        .andExpect(jsonPath("$.params['số phút']").value(10));
  }

  @Test
  void AT_02_APP04_saiLanThu5ThiHuyMa_msg04_02_guiLaiDuocNgay() throws Exception {
    registerEmail(email).andExpect(status().isOk());
    String code = lastCode();

    for (int remaining = 4; remaining >= 1; remaining--) {
      verifyOtp(wrong(code))
          .andExpect(status().isBadRequest())
          .andExpect(jsonPath("$.code").value("MSG-04-01"))
          .andExpect(jsonPath("$.params.n").value(remaining));
    }
    verifyOtp(wrong(code))
        .andExpect(status().isGone())
        .andExpect(jsonPath("$.code").value("MSG-04-02"))
        .andExpect(jsonPath("$.params['số lần tối đa']").value(5));

    // Mã đã bị hủy: nhập đúng cũng không dùng được
    verifyOtp(code).andExpect(jsonPath("$.code").value("MSG-04-02"));

    // "Gửi lại mã" bấm được ngay, mã mới dùng được
    resend().andExpect(status().isOk());
    verifyOtp(lastCode())
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.verificationToken").isString());
  }

  @Test
  void AT_03_APP04_nhapDungMaSauKhiHetHan_msg04_03() throws Exception {
    registerEmail(email).andExpect(status().isOk());
    String code = lastCode();
    // Mã gửi lúc T (hạn 5 phút), nhập lúc T + 5 phút 1 giây
    jdbc.update(
        "UPDATE email_otp SET expires_at = now() - interval '1 second' WHERE email_normalized = ?",
        email);

    verifyOtp(code)
        .andExpect(status().isGone())
        .andExpect(jsonPath("$.code").value("MSG-04-03"))
        .andExpect(jsonPath("$.verificationToken").doesNotExist());
    assertThat(count("SELECT count(*) FROM verification_session WHERE email_normalized = ?", email))
        .isZero();
  }

  @Test
  void AT_09_APP04_maMoiLamMaCuHetHieuLuc() throws Exception {
    registerEmail(email).andExpect(status().isOk());
    String oldCode = lastCode();
    do {
      resend().andExpect(status().isOk()).andExpect(jsonPath("$.email").value(email));
    } while (oldCode.equals(lastCode()));

    verifyOtp(oldCode)
        .andExpect(status().isBadRequest())
        .andExpect(jsonPath("$.code").value("MSG-04-01"));
    verifyOtp(lastCode()).andExpect(status().isOk());
  }

  @Test
  void AT_11_APP04_taiKhoanBiKhoa_maDungVanBaoMsg01_05_khongCapPhien() throws Exception {
    insertAccount("ACTIVE");
    forgotPassword().andExpect(status().isOk());
    jdbc.update("UPDATE app_user SET status = 'LOCKED' WHERE email_normalized = ?", email);

    verifyOtp("RESET_PASSWORD", lastCode())
        .andExpect(status().isForbidden())
        .andExpect(jsonPath("$.code").value("MSG-01-05"));
    assertThat(verificationSessions()).isZero();
  }

  @Test
  void AT_15_APP04_maCuaLuongNayKhongDungDuocChoLuongKia() throws Exception {
    registerEmail(email).andExpect(status().isOk());
    String registerCode = lastCode();

    // Chưa có mã đặt lại mật khẩu nào: mã đăng ký không được chấp nhận
    verifyOtp("RESET_PASSWORD", registerCode).andExpect(jsonPath("$.code").value("MSG-04-03"));
    assertThat(verificationSessions()).isZero();

    // Mã đăng ký vẫn dùng được đúng luồng
    verifyOtp(registerCode).andExpect(status().isOk());
  }

  @Test
  void AT_16_APP04_maDaDungKhongDungLaiDuoc() throws Exception {
    verifiedRegistration();

    verifyOtp(lastCode())
        .andExpect(status().isGone())
        .andExpect(jsonPath("$.code").value("MSG-04-03"));
    assertThat(verificationSessions()).isEqualTo(1);
  }

  @Test
  void AT_17_APP04_phienDangKy30Phut_phienDatLai10Phut() throws Exception {
    verifiedRegistration();
    insertAccount("ACTIVE");
    forgotPassword().andExpect(status().isOk());
    verifyOtp("RESET_PASSWORD", lastCode()).andExpect(status().isOk());

    assertThat(sessionMinutes("REGISTER")).isEqualTo(30);
    assertThat(sessionMinutes("RESET_PASSWORD")).isEqualTo(10);
  }

  @Test
  void AT_18_APP04_tieuDeVaNoiDungEmailTheoLuong() throws Exception {
    registerEmail(email).andExpect(status().isOk());
    assertLastMail("Mã xác nhận đăng ký GoTogether: ");

    insertAccount("ACTIVE");
    forgotPassword().andExpect(status().isOk());
    assertLastMail("Mã đặt lại mật khẩu GoTogether: ");
  }

  @Test
  void AT_19_APP04_vuotGioiHanTheoIpHoacThietBi_msg04_05() throws Exception {
    registerEmail(email).andExpect(status().isOk());

    // Email này mới gửi 1 mã, nhưng thiết bị đã gửi 10 mã (cho các email khác)
    insertSentCodes(9, "device_id", deviceId);
    resend()
        .andExpect(status().isTooManyRequests())
        .andExpect(jsonPath("$.code").value("MSG-04-05"));

    // Địa chỉ IP đã gửi 20 mã
    jdbc.update("DELETE FROM email_otp WHERE email_normalized LIKE ?", prefix + "-other%");
    insertSentCodes(19, "ip_address", ip);
    resend()
        .andExpect(status().isTooManyRequests())
        .andExpect(jsonPath("$.code").value("MSG-04-05"));

    jdbc.update("DELETE FROM email_otp WHERE email_normalized LIKE ?", prefix + "-other%");
    resend().andExpect(status().isOk());
  }

  // ---------- APP-52 ----------

  @Test
  void AT_01_APP52_phienDangKyQua30Phut_msg52_09_khongTaoTaiKhoan() throws Exception {
    String token = verifiedRegistration();
    // Xác thực email lúc T (phiên 30 phút), bấm "Hoàn tất" lúc T + 31 phút
    jdbc.update(
        "UPDATE verification_session SET expires_at = now() - interval '1 minute' WHERE email_normalized = ?",
        email);

    complete(token, prefix + "_new")
        .andExpect(status().isGone())
        .andExpect(jsonPath("$.code").value("MSG-52-09"));
    assertThat(accountsWithEmail()).isZero();
  }

  @Test
  void AT_02_APP52_thoatThiHuyPhien_khongCoTaiKhoan_dangNhapBaoMsg03_03() throws Exception {
    String token = verifiedRegistration();

    postJson("/auth/register/cancel", "{\"verificationToken\":\"%s\"}".formatted(token))
        .andExpect(status().isNoContent());

    complete(token, prefix + "_new").andExpect(jsonPath("$.code").value("MSG-52-09"));
    assertThat(accountsWithEmail()).isZero();
    postJson(
            "/auth/login",
            """
            {"identifier":"%s","password":"%s","device":%s,"attestationToken":"valid"}
            """
                .formatted(email, PASSWORD, device()))
        .andExpect(status().isUnauthorized())
        .andExpect(jsonPath("$.code").value("MSG-03-03"));
  }

  @Test
  void AT_03_APP52_tenDaCoNguoiDung_msg52_03_kem2GoiY_chonGoiYThiTaoDuoc() throws Exception {
    String taken = prefix + "_taken";
    jdbc.update("INSERT INTO app_user (username, status) VALUES (?, 'ACTIVE')", taken);
    String token = verifiedRegistration();

    // ba-notes 04/12/2026: tên trùng do máy chủ báo khi bấm "Hoàn tất" (bỏ kiểm tra khi rời ô)
    String body =
        complete(token, taken)
            .andExpect(status().isConflict())
            .andExpect(jsonPath("$.code").value("MSG-52-03"))
            .andReturn()
            .getResponse()
            .getContentAsString();
    String first = JsonPath.read(body, "$.params['gợi ý 1']");
    String second = JsonPath.read(body, "$.params['gợi ý 2']");
    assertThat(List.of(first, second))
        .doesNotHaveDuplicates()
        .allSatisfy(
            s -> {
              assertThat(s).isNotBlank().isNotEqualTo(taken).matches("[a-z0-9_]{4,20}");
              assertThat(count("SELECT count(*) FROM app_user WHERE username = ?", s)).isZero();
            });
    assertThat(accountsWithEmail()).isZero();

    // Chọn một tên gợi ý: hoàn tất đăng ký, đăng nhập luôn (AC-05)
    complete(token, first)
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.result").value("SUCCESS"))
        .andExpect(jsonPath("$.newAccount").value(true))
        .andExpect(jsonPath("$.tokens.refreshToken").isString());
    assertThat(accountsWithEmail()).isEqualTo(1);
    // BR-10 của APP-03: lưu đồng ý 2 văn bản đã tích ở APP-49
    assertThat(
            count(
                """
                SELECT count(*) FROM user_consent c JOIN app_user u ON u.id = c.user_id
                 WHERE u.email_normalized = ? AND c.source = 'REGISTER'
                """,
                email))
        .isEqualTo(2);
    // Phiên đăng ký dùng 1 lần
    complete(token, prefix + "_again").andExpect(jsonPath("$.code").value("MSG-52-09"));
  }

  // ---------- APP-49 (chưa có mục tiêu chí nghiệm thu) ----------

  @Test
  void APP49_BR10_buoc1ChiGuiMa_chuaTaoTaiKhoan() throws Exception {
    registerEmail(email)
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.email").value(email))
        .andExpect(jsonPath("$.codeExpiresAt").isString());

    assertThat(accountsWithEmail()).isZero();
    assertThat(
            count(
                """
                SELECT count(*) FROM email_otp WHERE email_normalized = ? AND purpose = 'REGISTER'
                   AND terms_version_id IS NOT NULL AND sensitive_version_id IS NOT NULL
                """,
                email))
        .isEqualTo(1);
  }

  @Test
  void APP49_V06_emailDaCoTaiKhoan_msg49_06_khongGuiMa() throws Exception {
    jdbc.update(
        "INSERT INTO app_user (username, email, email_normalized, status) VALUES (?, ?, ?, 'ACTIVE')",
        prefix + "_old",
        email,
        email);

    registerEmail(email.toUpperCase())
        .andExpect(status().isConflict())
        .andExpect(jsonPath("$.code").value("MSG-49-06"));
    verify(mailSender, never()).send(anyString(), anyString(), anyString());
  }

  @Test
  void APP49_V12_chuaTichDuDongY_msg49_12() throws Exception {
    postJson(
            "/auth/register/email",
            """
            {"email":"%s","acceptTerms":true,"acceptSensitiveData":false,"device":%s}
            """
                .formatted(email, device()))
        .andExpect(status().isBadRequest())
        .andExpect(jsonPath("$.code").value("MSG-49-12"));
    verify(mailSender, never()).send(anyString(), anyString(), anyString());
  }
}
