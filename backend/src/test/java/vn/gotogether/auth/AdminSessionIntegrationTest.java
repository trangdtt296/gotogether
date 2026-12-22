package vn.gotogether.auth;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.security.test.web.servlet.setup.SecurityMockMvcConfigurers.springSecurity;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.sql.Timestamp;
import java.time.Instant;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.context.WebApplicationContext;
import vn.gotogether.auth.service.AdminSessionService;
import vn.gotogether.auth.service.JwtService;
import vn.gotogether.shared.security.AdminRole;

/**
 * ADM-01 BR-05: phiên Web admin hết hạn sau 8 giờ hoặc 30 phút không thao tác. Rollback sau test.
 */
@SpringBootTest
@Transactional
class AdminSessionIntegrationTest {

  @Autowired AdminSessionService service;
  @Autowired JwtService jwtService;
  @Autowired JdbcTemplate jdbc;
  @Autowired WebApplicationContext context;

  long adminId;

  @BeforeEach
  void setUp() {
    adminId =
        jdbc.queryForObject(
            """
            INSERT INTO admin_account (email, full_name, role, status)
            VALUES ('zt-admin-session@test.invalid', 'Test', 'ADMIN', 'ACTIVE') RETURNING id
            """,
            Long.class);
  }

  private long session(Instant lastActivity, Instant expiresAt, Instant revokedAt) {
    return jdbc.queryForObject(
        """
        INSERT INTO admin_session (admin_id, token_hash, last_activity_at, expires_at, revoked_at)
        VALUES (?, gen_random_uuid()::text, ?, ?, ?) RETURNING id
        """,
        Long.class,
        adminId,
        Timestamp.from(lastActivity),
        Timestamp.from(expiresAt),
        revokedAt == null ? null : Timestamp.from(revokedAt));
  }

  private Instant lastActivity(long id) {
    return jdbc.queryForObject(
            "SELECT last_activity_at FROM admin_session WHERE id = ?", Timestamp.class, id)
        .toInstant();
  }

  @Test
  void BR05_phienConHanVaVuaThaoTacThiConHieuLuc() {
    Instant now = Instant.now();
    long id = session(now.minusSeconds(10 * 60), now.plusSeconds(3600), null);
    assertThat(service.checkAndTouch(id)).isTrue();
    // Lần thao tác cuối được ghi lại (gia hạn 30 phút chờ)
    assertThat(lastActivity(id)).isAfter(now.minusSeconds(5));
  }

  @Test
  void BR05_khongThaoTacQua30PhutThiHetPhien() {
    Instant now = Instant.now();
    long id = session(now.minusSeconds(31 * 60), now.plusSeconds(3600), null);
    assertThat(service.checkAndTouch(id)).isFalse();
  }

  @Test
  void BR05_qua8GioThiHetPhienDuVuaThaoTac() {
    Instant now = Instant.now();
    long id = session(now.minusSeconds(60), now.minusSeconds(1), null);
    assertThat(service.checkAndTouch(id)).isFalse();
  }

  @Test
  void phienDaHuyHoacKhongTonTaiThiHetPhien() {
    Instant now = Instant.now();
    long id = session(now, now.plusSeconds(3600), now.minusSeconds(1));
    assertThat(service.checkAndTouch(id)).isFalse();
    assertThat(service.checkAndTouch(-1)).isFalse();
  }

  @Test
  void thaoTacLienTiepTrong1PhutKhongGhiLaiDb() {
    Instant recent = Instant.now().minusSeconds(20);
    long id = session(recent, recent.plusSeconds(3600), null);
    // So với giá trị đọc lại từ DB (PostgreSQL làm tròn tới micro giây), không so với `recent`
    Instant before = lastActivity(id);
    assertThat(service.checkAndTouch(id)).isTrue();
    assertThat(lastActivity(id)).isEqualTo(before);
  }

  @Test
  void BR05_tokenAdminCuaPhienHetHanBiTuChoi401() throws Exception {
    Instant now = Instant.now();
    long id = session(now.minusSeconds(31 * 60), now.plusSeconds(3600), null);
    String token =
        jwtService
            .issueAdminToken(adminId, id, AdminRole.ADMIN, null, Instant.now().plusSeconds(3600))
            .value();
    MockMvc mvc = MockMvcBuilders.webAppContextSetup(context).apply(springSecurity()).build();
    mvc.perform(post("/app/auth/logout").header("Authorization", "Bearer " + token))
        .andExpect(status().isUnauthorized());
  }
}
