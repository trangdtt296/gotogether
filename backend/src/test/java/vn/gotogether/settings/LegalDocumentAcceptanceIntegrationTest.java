package vn.gotogether.settings;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.security.test.web.servlet.setup.SecurityMockMvcConfigurers.springSecurity;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.jayway.jsonpath.JsonPath;
import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import java.sql.Timestamp;
import java.time.Instant;
import java.util.List;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.context.WebApplicationContext;
import vn.gotogether.auth.service.JwtService;
import vn.gotogether.shared.security.AdminRole;

/**
 * AT phía máy chủ của ADM-26: Quản trị đăng phiên bản, người dùng mở app thì có / không bị hỏi đồng
 * ý lại (APP-07 BR-14). Giờ hiệu lực được kéo về quá khứ bằng SQL để mô phỏng thời gian trôi qua.
 * Rollback sau test.
 */
@SpringBootTest
@Transactional
class LegalDocumentAcceptanceIntegrationTest {

  private static final String PASSWORD = "Matkhau@123";
  private static final String TYPE = "TERMS_PRIVACY";

  @Autowired WebApplicationContext context;
  @Autowired JdbcTemplate jdbc;
  @Autowired JwtService jwtService;
  @Autowired PasswordEncoder passwordEncoder;
  @PersistenceContext EntityManager em;

  MockMvc mvc;
  String adminToken;
  String appToken;

  @BeforeEach
  void setUp() throws Exception {
    mvc = MockMvcBuilders.webAppContextSetup(context).apply(springSecurity()).build();
    baselineVersions();
    adminToken = adminToken();
    appToken = appToken();
    // Người dùng đã đồng ý mọi phiên bản đang hiệu lực: chỉ phiên bản mới của test mới làm đổi
    String json = session();
    if (JsonPath.<Boolean>read(json, "$.consentRequired")) {
      consent(JsonPath.<List<Number>>read(json, "$.consentUpdate.documents[*].id"));
    }
    assertThat(JsonPath.<Boolean>read(session(), "$.consentRequired")).isFalse();
  }

  @Test
  void AT01_ADM26_dangPhienBanMoiCoHoiDongYLai_nguoiDungMoApp_hienBangDongYVoiTomTat()
      throws Exception {
    String summary = "Bổ sung quy định về ảnh có khuôn mặt.";
    long id = publish(true, summary);
    takeEffect(id);

    String json = session();
    assertThat(JsonPath.<Boolean>read(json, "$.consentRequired")).isTrue();
    assertThat(JsonPath.<String>read(json, "$.consentUpdate.changeSummary")).contains(summary);
    List<Number> documents = JsonPath.read(json, "$.consentUpdate.documents[*].id");
    assertThat(documents).contains((int) id);

    // Đồng ý xong thì không bị hỏi nữa
    consent(documents);
    assertThat(JsonPath.<Boolean>read(session(), "$.consentRequired")).isFalse();
  }

  @Test
  void AT02_ADM26_dangPhienBanKhongHoiDongYLai_nguoiDungKhongBiHoi_trangDieuKhoanHienBanMoi()
      throws Exception {
    long id = publish(false, null);
    takeEffect(id);

    assertThat(JsonPath.<Boolean>read(session(), "$.consentRequired")).isFalse();
    String label =
        jdbc.queryForObject(
            "SELECT version_no || '.' || version_minor FROM legal_document_version WHERE id = ?",
            String.class,
            id);
    mvc.perform(get("/public/legal-documents/" + TYPE))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.id").value(id))
        .andExpect(jsonPath("$.versionLabel").value(label))
        .andExpect(
            jsonPath("$.content").value(org.hamcrest.Matchers.containsString("Nội dung ZT")));
  }

  // ---------- Dữ liệu và gọi API ----------

  /** CSDL trống (CI) chưa có bản điều khoản nào: thêm bản 1.0 đang hiệu lực cho cả 2 văn bản. */
  private void baselineVersions() {
    for (String type : List.of("TERMS_PRIVACY", "SENSITIVE_DATA")) {
      Long count =
          jdbc.queryForObject(
              "SELECT count(*) FROM legal_document_version WHERE doc_type = ?", Long.class, type);
      if (count == 0) {
        jdbc.update(
            "INSERT INTO legal_document_version (doc_type, version_no, content, effective_at)"
                + " VALUES (?, 1, 'Bản nền của test', now() - interval '30 days')",
            type);
      }
    }
  }

  private long publish(boolean reconsent, String summary) throws Exception {
    String body =
        """
        {"content":"<p>Nội dung ZT</p>","changeSummary":%s,"effectiveAt":"%s","requireReconsent":%b}"""
            .formatted(
                summary == null ? "null" : "\"" + summary + "\"",
                Instant.now().plusSeconds(3600),
                reconsent);
    String json =
        mvc.perform(
                post("/admin/legal-documents/" + TYPE + "/versions")
                    .header("Authorization", "Bearer " + adminToken)
                    .contentType(MediaType.APPLICATION_JSON)
                    .content(body))
            .andExpect(status().is2xxSuccessful())
            .andReturn()
            .getResponse()
            .getContentAsString();
    return JsonPath.<Number>read(json, "$.id").longValue();
  }

  /** Mô phỏng tới giờ hiệu lực (ví dụ 01/12 00:00, người dùng mở app lúc 08:00). */
  private void takeEffect(long id) {
    em.flush();
    jdbc.update(
        "UPDATE legal_document_version SET effective_at = now() - interval '8 hours' WHERE id = ?",
        id);
    em.clear();
  }

  private String session() throws Exception {
    return mvc.perform(get("/app/auth/session").header("Authorization", "Bearer " + appToken))
        .andExpect(status().isOk())
        .andReturn()
        .getResponse()
        .getContentAsString();
  }

  private void consent(List<Number> ids) throws Exception {
    mvc.perform(
            post("/app/auth/consents")
                .header("Authorization", "Bearer " + appToken)
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"documentIds\":%s}".formatted(ids)))
        .andExpect(status().isNoContent());
  }

  private String appToken() throws Exception {
    String username = "zt_adm26_" + System.nanoTime() % 1_000_000;
    jdbc.update(
        "INSERT INTO app_user (username, email, email_normalized, password_hash, status)"
            + " VALUES (?, ?, ?, ?, 'ACTIVE')",
        username,
        username + "@example.com",
        username + "@example.com",
        passwordEncoder.encode(PASSWORD));
    String json =
        mvc.perform(
                post("/auth/login")
                    .contentType(MediaType.APPLICATION_JSON)
                    .content(
                        ("{\"identifier\":\"%s\",\"password\":\"%s\",\"device\":{\"deviceId\":"
                                + "\"zt-adm26\",\"deviceName\":\"Pixel\",\"platform\":\"ANDROID\"}}")
                            .formatted(username, PASSWORD)))
            .andExpect(status().isOk())
            .andReturn()
            .getResponse()
            .getContentAsString();
    return JsonPath.read(json, "$.tokens.accessToken");
  }

  private String adminToken() {
    long adminId =
        jdbc.queryForObject(
            "INSERT INTO admin_account (email, full_name, role, status) VALUES"
                + " ('zt-adm26@test.invalid', 'Test', 'ADMIN', 'ACTIVE') RETURNING id",
            Long.class);
    Instant now = Instant.now();
    long session =
        jdbc.queryForObject(
            "INSERT INTO admin_session (admin_id, token_hash, last_activity_at, expires_at)"
                + " VALUES (?, gen_random_uuid()::text, ?, ?) RETURNING id",
            Long.class,
            adminId,
            Timestamp.from(now),
            Timestamp.from(now.plusSeconds(3600)));
    return jwtService
        .issueAdminToken(adminId, session, AdminRole.ADMIN, null, now.plusSeconds(3600))
        .value();
  }
}
