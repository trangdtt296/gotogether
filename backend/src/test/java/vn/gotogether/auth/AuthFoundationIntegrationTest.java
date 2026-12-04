package vn.gotogether.auth;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.security.test.web.servlet.setup.SecurityMockMvcConfigurers.springSecurity;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.time.Instant;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.context.WebApplicationContext;
import vn.gotogether.auth.domain.DevicePlatform;
import vn.gotogether.auth.domain.LoginMethod;
import vn.gotogether.auth.service.AppSessionService;
import vn.gotogether.auth.service.DeviceInfo;
import vn.gotogether.auth.service.IssuedSession;
import vn.gotogether.auth.service.JwtService;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.shared.security.AdminRole;

/**
 * Chạy thật qua filter bảo mật và database dùng chung {@code gotogether_dev}. Mỗi test rollback nên
 * không để lại dữ liệu.
 */
@SpringBootTest
@Transactional
class AuthFoundationIntegrationTest {

  @Autowired WebApplicationContext context;
  @Autowired AppSessionService sessions;
  @Autowired JwtService jwtService;
  @Autowired SystemParameterApi params;
  @Autowired JdbcTemplate jdbc;

  MockMvc mvc;
  long userId;

  @BeforeEach
  void setUp() {
    mvc = MockMvcBuilders.webAppContextSetup(context).apply(springSecurity()).build();
    userId =
        jdbc.queryForObject(
            "INSERT INTO app_user (username, status) VALUES ('kan15_test', 'ACTIVE') RETURNING id",
            Long.class);
  }

  private IssuedSession login() {
    return sessions.create(
        userId, LoginMethod.PASSWORD, new DeviceInfo("d1", "Test", DevicePlatform.IOS, null));
  }

  @Test
  void QD47_docThamSoTuBangSystemParameter() {
    assertThat(params.getInt(ParamKey.AUTH_SESSION_IDLE_DAYS)).isPositive();
  }

  @Test
  void khongCoTokenThi401VaMsg01_04() throws Exception {
    mvc.perform(post("/app/auth/logout"))
        .andExpect(status().isUnauthorized())
        .andExpect(jsonPath("$.code").value("MSG-01-04"));
  }

  @Test
  void tokenSaiThi401VaMsg01_04() throws Exception {
    mvc.perform(post("/app/auth/logout").header("Authorization", "Bearer khong-phai-jwt"))
        .andExpect(status().isUnauthorized())
        .andExpect(jsonPath("$.code").value("MSG-01-04"));
  }

  @Test
  void APP03_BR09_lamMoiRoiDangXuat() throws Exception {
    IssuedSession first = login();

    String body =
        mvc.perform(
                post("/auth/refresh")
                    .contentType(MediaType.APPLICATION_JSON)
                    .content("{\"refreshToken\":\"" + first.refreshToken() + "\"}"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.accessToken").isString())
            .andReturn()
            .getResponse()
            .getContentAsString();
    assertThat(body).doesNotContain(first.refreshToken());

    // Refresh token cũ chỉ dùng 1 lần
    mvc.perform(
            post("/auth/refresh")
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"refreshToken\":\"" + first.refreshToken() + "\"}"))
        .andExpect(status().isUnauthorized())
        .andExpect(jsonPath("$.code").value("MSG-01-04"));

    mvc.perform(post("/app/auth/logout").header("Authorization", "Bearer " + first.accessToken()))
        .andExpect(status().isNoContent());

    // Đã đăng xuất thì access token cũ bị từ chối ngay, không chờ hết hạn
    mvc.perform(post("/app/auth/logout").header("Authorization", "Bearer " + first.accessToken()))
        .andExpect(status().isUnauthorized());
  }

  @Test
  void ADM01_BR01_tokenNguoiChoiKhongGoiDuocApiAdmin() throws Exception {
    IssuedSession s = login();
    mvc.perform(get("/admin/anything").header("Authorization", "Bearer " + s.accessToken()))
        .andExpect(status().isForbidden())
        .andExpect(jsonPath("$.code").value("ERR_FORBIDDEN"));
  }

  @Test
  void tokenAdminKhongGoiDuocApiApp() throws Exception {
    // Phiên admin thật (ADM-01 BR-05 kiểm tra admin_session), rollback sau test
    long adminId =
        jdbc.queryForObject(
            """
            INSERT INTO admin_account (email, full_name, role, status)
            VALUES ('zt-foundation@test.invalid', 'Test', 'ADMIN', 'ACTIVE') RETURNING id
            """,
            Long.class);
    long sessionId =
        jdbc.queryForObject(
            """
            INSERT INTO admin_session (admin_id, token_hash, expires_at)
            VALUES (?, 'zt-foundation', now() + interval '1 hour') RETURNING id
            """,
            Long.class,
            adminId);
    String admin =
        jwtService
            .issueAdminToken(
                adminId, sessionId, AdminRole.ADMIN, null, Instant.now().plusSeconds(3600))
            .value();
    mvc.perform(post("/app/auth/logout").header("Authorization", "Bearer " + admin))
        .andExpect(status().isForbidden())
        .andExpect(jsonPath("$.code").value("ERR_FORBIDDEN"));
  }
}
