package vn.gotogether.moderation;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.hasItem;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.doThrow;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.springframework.security.test.web.servlet.setup.SecurityMockMvcConfigurers.springSecurity;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import jakarta.persistence.EntityManager;
import java.nio.charset.StandardCharsets;
import java.sql.Timestamp;
import java.time.Instant;
import java.util.concurrent.ThreadLocalRandom;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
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
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.context.WebApplicationContext;
import vn.gotogether.auth.service.JwtService;
import vn.gotogether.shared.mail.AppMailSender;
import vn.gotogether.shared.security.AdminRole;

/**
 * Bản sao dữ liệu cá nhân: ADM-24 A2 và tab "Yêu cầu bản sao dữ liệu" ở ADM-16. Mỗi test rollback.
 */
@SpringBootTest
@Transactional
class DataExportAcceptanceIntegrationTest {

  private static final String CODE = "270419";

  @Autowired WebApplicationContext context;
  @Autowired JdbcTemplate jdbc;
  @Autowired JwtService jwtService;
  @Autowired PasswordEncoder passwordEncoder;
  @Autowired EntityManager entityManager;
  @MockitoBean AppMailSender mailSender;

  final int seed = ThreadLocalRandom.current().nextInt(100_000, 999_999);
  final String email = "zt24x" + seed + "@congty.vn";
  MockMvc mvc;
  String moderator;
  long user;

  @BeforeEach
  void setUp() {
    mvc = MockMvcBuilders.webAppContextSetup(context).apply(springSecurity()).build();
    moderator = token(AdminRole.MODERATOR);
    user =
        id(
            "INSERT INTO app_user (username, display_name, email, email_normalized, status)"
                + " VALUES (?, '<b>Mai</b>', ?, ?, 'ACTIVE') RETURNING id",
            "zt24x" + seed,
            email,
            email);
  }

  @Test
  void AT_04_ADM24_nhapMaDung_vaoTabYeuCauDuLieu_han10Ngay() throws Exception {
    request().andExpect(status().isOk()).andExpect(jsonPath("$.dueAt").isString());
    assertThat(
            jdbc.queryForObject(
                "SELECT due_at - requested_at = interval '10 days' FROM data_export_request"
                    + " WHERE user_id = ? AND source = 'WEB' AND status = 'PENDING'",
                Boolean.class,
                user))
        .isTrue();
    list(true)
        .andExpect(jsonPath("$.items[*].userId").value(hasItem((int) user)))
        .andExpect(jsonPath("$.items[*].email").value(hasItem(email)));
  }

  @Test
  void AT_05_ADM24_quanTriGui_taiDuocTepChiCoDuLieuCuaMinh() throws Exception {
    long city =
        id(
            "INSERT INTO city (code, name, short_name, created_at)"
                + " VALUES (?, 'ZT Thành phố', 'ZT', now()) RETURNING id",
            "X" + seed);
    long other =
        id(
            "INSERT INTO app_user (username, display_name, status)"
                + " VALUES (?, 'Người Khác', 'ACTIVE') RETURNING id",
            "zt24y" + seed);
    long group =
        id(
            "INSERT INTO player_group (city_id, name, invite_code, leader_user_id)"
                + " VALUES (?, 'Nhóm Đi Đâu Đó', ?, ?) RETURNING id",
            city,
            String.valueOf(seed),
            other);
    for (Object[] m : new Object[][] {{other, "LEADER"}, {user, "MEMBER"}}) {
      jdbc.update(
          "INSERT INTO group_member (group_id, user_id, city_id, role) VALUES (?, ?, ?, ?)",
          group,
          m[0],
          city,
          m[1]);
    }
    jdbc.update(
        "INSERT INTO mission_proposal (user_id, city_id, title, description, location_type)"
            + " VALUES (?, ?, 'Chợ đêm', 'Ăn ba món lạ', 'CITY_FREE')",
        user,
        city);
    request();

    send(requestId()).andExpect(status().isNoContent());

    String html =
        download(mailedToken())
            .andExpect(status().isOk())
            .andExpect(
                header()
                    .string("Content-Disposition", "attachment; filename=\"gotogether-data.html\""))
            .andExpect(header().string("Cache-Control", "no-store"))
            .andReturn()
            .getResponse()
            .getContentAsString(StandardCharsets.UTF_8);
    assertThat(html)
        .contains(email, "Nhóm Đi Đâu Đó", "Thành viên", "Chợ đêm", "Ăn ba món lạ")
        // Tên do người dùng nhập không thành thẻ HTML
        .contains("&lt;b&gt;Mai&lt;/b&gt;")
        .doesNotContain("<b>Mai</b>", "Người Khác", "<img");
    // ADM-16 BR-02
    assertThat(
            jdbc.queryForObject(
                "SELECT count(*) FROM admin_audit_log"
                    + " WHERE action = 'USER_DATA_EXPORT_SEND' AND target_id = ?",
                Long.class,
                String.valueOf(user)))
        .isEqualTo(1);
    assertThat(
            jdbc.queryForObject(
                "SELECT expires_at - ready_at = interval '7 days' FROM data_export_request"
                    + " WHERE user_id = ?",
                Boolean.class,
                user))
        .isTrue();
  }

  @Test
  void AT_06_ADM24_linkHetHanHoacSai_traMsgA24_08() throws Exception {
    download("khong-co").andExpect(status().isGone());
    request();
    send(requestId());
    String token = mailedToken();
    jdbc.update(
        "UPDATE data_export_request SET expires_at = now() - interval '1 second'"
            + " WHERE user_id = ?",
        user);
    download(token).andExpect(status().isGone()).andExpect(jsonPath("$.code").value("MSG-A24-08"));
  }

  @Test
  void BR_08_ADM24_dangCoYeuCauCho_khongTaoThemKhongDoiHan() throws Exception {
    request();
    jdbc.update(
        "UPDATE data_export_request SET due_at = '2026-01-05T03:00:00Z' WHERE user_id = ?", user);
    request().andExpect(jsonPath("$.dueAt").value("2026-01-05T03:00:00Z"));
    assertThat(
            jdbc.queryForObject(
                "SELECT count(*) FROM data_export_request WHERE user_id = ?", Long.class, user))
        .isEqualTo(1);
  }

  @Test
  void ADM24_taiKhoanBiKhoa_vanYeuCauDuocBanSao() throws Exception {
    jdbc.update("UPDATE app_user SET status = 'LOCKED' WHERE id = ?", user);
    request().andExpect(status().isOk());
  }

  @Test
  void E3_ADM24_maSai_khongTaoYeuCau() throws Exception {
    otp();
    postJson(
            "/public/data-export/verify", "{\"email\":\"%s\",\"code\":\"000000\"}".formatted(email))
        .andExpect(status().isBadRequest())
        .andExpect(jsonPath("$.code").value("MSG-04-01"));
    assertThat(
            jdbc.queryForObject(
                "SELECT count(*) FROM data_export_request WHERE user_id = ?", Long.class, user))
        .isZero();
  }

  @Test
  void E1_ADM24_emailLa_traKetQuaNhuThuong() throws Exception {
    for (String address : new String[] {email, "la-" + email}) {
      postJson("/public/data-export/code", "{\"email\":\"%s\"}".formatted(address))
          .andExpect(status().isOk())
          .andExpect(jsonPath("$.ttlMinutes").isNumber());
    }
  }

  @Test
  void ADM16_guiLaiYeuCauDaGui_biTuChoi() throws Exception {
    request();
    long id = requestId();
    send(id).andExpect(status().isNoContent());
    send(id).andExpect(status().isConflict());
  }

  @Test
  void ADM16_emailLoi_traMsgA16_07() throws Exception {
    doThrow(new IllegalStateException("smtp")).when(mailSender).send(any(), any(), any());
    request();
    send(requestId())
        .andExpect(status().isBadGateway())
        .andExpect(jsonPath("$.code").value("MSG-A16-07"));
  }

  @Test
  void ADM16_vaiTroNoiDung_khongXemKhongGuiDuoc() throws Exception {
    request();
    long id = requestId();
    String content = token(AdminRole.CONTENT);
    call(content, get("/admin/data-export-requests")).andExpect(status().isForbidden());
    call(content, post("/admin/data-export-requests/{id}/send", id))
        .andExpect(status().isForbidden());
    verify(mailSender, never()).send(anyString(), anyString(), anyString());
  }

  // ---------- Dữ liệu và gọi API ----------

  private void otp() {
    jdbc.update(
        "INSERT INTO email_otp (email_normalized, purpose, code_hash, sent_at, expires_at)"
            + " VALUES (?, 'EXPORT_DATA', ?, now(), now() + interval '5 minutes')",
        email,
        passwordEncoder.encode(CODE));
  }

  /** Nhập đúng mã. */
  private ResultActions request() throws Exception {
    otp();
    return postJson(
        "/public/data-export/verify", "{\"email\":\"%s\",\"code\":\"%s\"}".formatted(email, CODE));
  }

  private long requestId() {
    return id("SELECT id FROM data_export_request WHERE user_id = ?", user);
  }

  private ResultActions list(boolean pendingOnly) throws Exception {
    return call(
            moderator,
            get("/admin/data-export-requests")
                .param("pendingOnly", String.valueOf(pendingOnly))
                .param("size", "100"))
        .andExpect(status().isOk());
  }

  private ResultActions send(long id) throws Exception {
    return call(moderator, post("/admin/data-export-requests/{id}/send", id));
  }

  private ResultActions download(String token) throws Exception {
    return postJson("/public/data-export/file", "{\"token\":\"%s\"}".formatted(token));
  }

  private String mailedToken() {
    ArgumentCaptor<String> body = ArgumentCaptor.forClass(String.class);
    verify(mailSender).send(eq(email), anyString(), body.capture());
    Matcher link = Pattern.compile("/data-export#(\\S+)").matcher(body.getValue());
    assertThat(link.find()).isTrue();
    return link.group(1);
  }

  private long id(String sql, Object... args) {
    return jdbc.queryForObject(sql, Long.class, args);
  }

  private String token(AdminRole role) {
    long account =
        id(
            "INSERT INTO admin_account (email, full_name, role, status, password_hash)"
                + " VALUES (?, 'Lan', ?, 'ACTIVE', 'x') RETURNING id",
            "zt24x-" + seed + "-" + role + "@test.invalid",
            role.name());
    Instant expires = Instant.now().plusSeconds(3600);
    long session =
        id(
            "INSERT INTO admin_session (admin_id, token_hash, last_activity_at, expires_at)"
                + " VALUES (?, gen_random_uuid()::text, now(), ?) RETURNING id",
            account,
            Timestamp.from(expires));
    return jwtService.issueAdminToken(account, session, role, null, expires).value();
  }

  private ResultActions call(String token, MockHttpServletRequestBuilder request) throws Exception {
    return perform(request.header("Authorization", "Bearer " + token));
  }

  private ResultActions postJson(String path, String body) throws Exception {
    return perform(post(path).contentType(MediaType.APPLICATION_JSON).content(body));
  }

  private ResultActions perform(MockHttpServletRequestBuilder request) throws Exception {
    entityManager.flush();
    entityManager.clear();
    return mvc.perform(request);
  }
}
