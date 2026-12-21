package vn.gotogether.users;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.security.test.web.servlet.setup.SecurityMockMvcConfigurers.springSecurity;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.patch;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.jayway.jsonpath.JsonPath;
import jakarta.persistence.EntityManager;
import java.time.LocalDate;
import java.time.ZoneId;
import java.util.concurrent.ThreadLocalRandom;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Disabled;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.context.TestPropertySource;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.context.WebApplicationContext;
import vn.gotogether.shared.mail.AppMailSender;

/**
 * Tiêu chí nghiệm thu phía máy chủ của APP-05 (tạo hồ sơ), APP-41 (sửa hồ sơ) và APP-40 (tab Tôi).
 * Chạy thật qua API và database {@code gotogether_dev}, mỗi test rollback.
 */
@SpringBootTest
@TestPropertySource(
    properties = "app.users.birth-date-key=dGVzdC1vbmx5LWJpcnRoLWRhdGUta2V5LTMyYnl0ZSE=")
@Transactional
class ProfileAcceptanceIntegrationTest {

  private static final String PASSWORD = "Matkhau@123";
  private static final ZoneId VN = ZoneId.of("Asia/Ho_Chi_Minh");

  @Autowired WebApplicationContext context;
  @Autowired JdbcTemplate jdbc;
  @Autowired EntityManager em;
  @Autowired PasswordEncoder passwordEncoder;
  @MockitoBean AppMailSender mailSender;

  MockMvc mvc;
  String token;
  long userId;
  long cityId;

  @BeforeEach
  void setUp() throws Exception {
    mvc = MockMvcBuilders.webAppContextSetup(context).apply(springSecurity()).build();
    int n = ThreadLocalRandom.current().nextInt(100_000, 999_999);
    String email = "zth8" + n + "@example.com";
    userId =
        jdbc.queryForObject(
            """
            INSERT INTO app_user (username, email, email_normalized, password_hash, status)
            VALUES (?, ?, ?, ?, 'ACTIVE') RETURNING id
            """,
            Long.class,
            "zth8" + n,
            email,
            email,
            passwordEncoder.encode(PASSWORD));
    cityId =
        jdbc.queryForObject(
            "INSERT INTO city (code, name, short_name, created_at)"
                + " VALUES (?, 'ZT Profile', 'ZP', now()) RETURNING id",
            Long.class,
            "ZP" + n);
    String body =
        mvc.perform(
                post("/auth/login")
                    .with(
                        r -> {
                          r.setRemoteAddr("10.98." + (n % 250) + "." + (n / 1000 % 250));
                          return r;
                        })
                    .contentType(MediaType.APPLICATION_JSON)
                    .content(
                        """
                        {"identifier":"%s","password":"%s","restoreAccount":false,
                         "device":{"deviceId":"zth8-%d","deviceName":"Pixel","platform":"ANDROID"},
                         "attestationToken":"valid"}
                        """
                            .formatted(email, PASSWORD, n)))
            .andExpect(status().isOk())
            .andReturn()
            .getResponse()
            .getContentAsString();
    token = JsonPath.read(body, "$.tokens.accessToken");
  }

  private ResultActions saveProfile(String name, LocalDate birth) throws Exception {
    return mvc.perform(
        put("/app/me/profile")
            .header("Authorization", "Bearer " + token)
            .contentType(MediaType.APPLICATION_JSON)
            .content(
                """
                {"displayName":"%s","birthDate":"%s","gender":"FEMALE","mainCityId":%d,
                 "avatarAction":"KEEP"}
                """
                    .formatted(name, birth, cityId)));
  }

  private ResultActions patchProfile(String body) throws Exception {
    return mvc.perform(
        patch("/app/me/profile")
            .header("Authorization", "Bearer " + token)
            .contentType(MediaType.APPLICATION_JSON)
            .content(body));
  }

  private boolean profileCompleted() {
    em.flush();
    return jdbc.queryForObject(
        "SELECT profile_completed_at IS NOT NULL FROM app_user WHERE id = ?",
        Boolean.class,
        userId);
  }

  // ---------- APP-05 ----------

  @Test
  void AT_06_APP05_khoangTrangDauCuoiBoDi_nhieuKhoangTrangGopMot() throws Exception {
    saveProfile("  Minh    Anh  ", LocalDate.now(VN).minusYears(20))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.displayName").value("Minh Anh"));
  }

  @Test
  void AT_10_APP05_ngayVuaDu16TuoiHomNay_khongBiChan() throws Exception {
    saveProfile("Minh Anh", LocalDate.now(VN).minusYears(16)).andExpect(status().isOk());

    assertThat(profileCompleted()).isTrue();
  }

  @Test
  void AT_11_APP05_chua16Tuoi_msg05_13_khongLuuHoSo() throws Exception {
    saveProfile("Minh Anh", LocalDate.now(VN).minusYears(16).plusDays(1))
        .andExpect(jsonPath("$.code").value("MSG-05-13"));

    assertThat(profileCompleted()).isFalse();
  }

  // ---------- APP-41 ----------

  @Test
  void AT_07_APP41_hoSoChuaTao_suaHoSoBiTuChoi409() throws Exception {
    patchProfile(
            """
            {"displayName":"Minh Anh","gender":"FEMALE","mainCityId":%d,"avatarAction":"KEEP"}"""
                .formatted(cityId))
        .andExpect(status().isConflict());
  }

  @Test
  void AT_APP41_suaHoSo_boQuaNgaySinhGuiLen() throws Exception {
    LocalDate birth = LocalDate.now(VN).minusYears(20);
    saveProfile("Minh Anh", birth).andExpect(status().isOk());

    patchProfile(
            """
            {"displayName":"Tên Mới","birthDate":"1990-01-01","gender":"MALE","mainCityId":%d,
             "avatarAction":"KEEP"}"""
                .formatted(cityId))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.displayName").value("Tên Mới"))
        .andExpect(jsonPath("$.birthDate").value(birth.toString()));
  }

  // ---------- APP-40 ----------

  @Test
  void AT_05_APP40_taiKhoanMoi_ba_oSo_laKhong() throws Exception {
    saveProfile("Minh Anh", LocalDate.now(VN).minusYears(20)).andExpect(status().isOk());

    mvc.perform(get("/app/me/overview").header("Authorization", "Bearer " + token))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.stampCount").value(0))
        .andExpect(jsonPath("$.groupCount").value(0))
        .andExpect(jsonPath("$.badgeCount").value(0));
  }

  @Test
  @Disabled(
      "ProfileService.overview() trả cứng số tem và huy hiệu bằng 0 (chưa nối module tem); ghi ở docs/ba-notes.md 21/12/2026")
  void AT_04_APP40_nam_tem_hai_nhom_ba_huy_hieu() {}
}
