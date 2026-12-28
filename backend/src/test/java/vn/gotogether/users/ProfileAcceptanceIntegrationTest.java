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
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ThreadLocalRandom;
import org.junit.jupiter.api.BeforeEach;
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
import vn.gotogether.stamps.api.StampApi;

/**
 * Tiêu chí nghiệm thu phía máy chủ của APP-05 (tạo hồ sơ), APP-41 (sửa hồ sơ) và APP-40 (tab Hồ
 * sơ). Chạy thật qua API và database {@code gotogether_dev}, mỗi test rollback.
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
  @Autowired StampApi stamps;
  final Map<Long, long[]> seasonWeek = new HashMap<>();
  int missionNo;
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
  void AT_04_APP40_nam_tem_hai_nhom_ba_huy_hieu() throws Exception {
    saveProfile("Minh Anh", LocalDate.now(VN).minusYears(20)).andExpect(status().isOk());
    long otherCity =
        jdbc.queryForObject(
            "INSERT INTO city (code, name, short_name, created_at)"
                + " VALUES (?, 'ZT Profile 2', 'ZQ', now()) RETURNING id",
            Long.class,
            "ZQ" + userId);
    // 2 nhóm ở 2 thành phố; 5 tem: 3 ở thành phố chính, 2 ở thành phố kia
    long groupA = groupOf(cityId, "ZT A");
    long groupB = groupOf(otherCity, "ZT B");
    for (String slot : List.of("EASY", "MEDIUM", "HARD")) {
      awardStamp(cityId, groupA, slot);
    }
    for (String slot : List.of("EASY", "MEDIUM")) {
      awardStamp(otherCity, groupB, slot);
    }
    // Huy hiệu: FIRST_TRIP, BACKPACKER (2 thành phố) do máy chủ xét; PATHFINDER đã nhận từ trước;
    // RARE_HUNTER đang tắt nên không đếm
    jdbc.update(
        "INSERT INTO user_badge (user_id, badge_id, awarded_at)"
            + " SELECT ?, id, now() FROM badge WHERE code IN ('PATHFINDER', 'RARE_HUNTER')",
        userId);
    jdbc.update("UPDATE badge SET enabled = false WHERE code = 'RARE_HUNTER'");

    mvc.perform(get("/app/me/overview").header("Authorization", "Bearer " + token))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.stampCount").value(5))
        .andExpect(jsonPath("$.groupCount").value(2))
        .andExpect(jsonPath("$.badgeCount").value(3));
  }

  private long groupOf(long city, String name) {
    long group =
        jdbc.queryForObject(
            "INSERT INTO player_group (city_id, name, invite_code, leader_user_id)"
                + " VALUES (?, ?, ?, ?) RETURNING id",
            Long.class,
            city,
            name,
            "ZTPF" + name.charAt(name.length() - 1), // cột 6 ký tự, không ghép id
            userId);
    jdbc.update(
        "INSERT INTO group_member (group_id, user_id, city_id, role) VALUES (?, ?, ?, 'LEADER')",
        group,
        userId,
        city);
    return group;
  }

  /** Mùa thử 4 tuần (đủ độ dài tối thiểu) và tuần 1 đang chạy: {mùa, tuần}. */
  private long[] newSeasonWeek(long city) {
    long season =
        jdbc.queryForObject(
            "INSERT INTO season (city_id, name, start_date, end_date, published_at)"
                + " VALUES (?, 'ZT', current_date - 1, current_date + 26, now()) RETURNING id",
            Long.class,
            city);
    long week =
        jdbc.queryForObject(
            "INSERT INTO season_week (season_id, week_no, start_at, end_at)"
                + " VALUES (?, 1, now() - interval '1 day', now() + interval '6 days') RETURNING id",
            Long.class,
            season);
    // Đủ 4 tuần như mùa thật, để không bị tính là "đã chơi trọn mùa" (huy hiệu FULL_SEASON)
    jdbc.update(
        "INSERT INTO season_week (season_id, week_no, start_at, end_at)"
            + " SELECT ?, n, now() + make_interval(days => 7 * n - 8),"
            + " now() + make_interval(days => 7 * n - 1) FROM generate_series(2, 4) n",
        season);
    return new long[] {season, week};
  }

  /** Một lượt hoàn thành ở tuần đang chạy của mùa thử, trao tem qua module stamps. */
  private void awardStamp(long city, long group, String slot) {
    long[] sw = seasonWeek.computeIfAbsent(city, this::newSeasonWeek);
    long season = sw[0];
    long week = sw[1];
    long mission =
        jdbc.queryForObject(
            "INSERT INTO mission (code, city_id, title, description, mission_type, difficulty,"
                + " status) VALUES (?, ?, 'X', 'x', 'CITY_FREE', ?, 'READY') RETURNING id",
            Long.class,
            "ZT-P" + ++missionNo,
            city,
            slot);
    long schedule =
        jdbc.queryForObject(
            "INSERT INTO mission_schedule (season_id, season_week_id, city_id, slot, mission_id)"
                + " VALUES (?, ?, ?, ?, ?) RETURNING id",
            Long.class,
            season,
            week,
            city,
            slot,
            mission);
    long attempt =
        jdbc.queryForObject(
            "INSERT INTO mission_attempt (mission_schedule_id, mission_id, group_id, user_id,"
                + " submit_deadline_at) VALUES (?, ?, ?, ?, now()) RETURNING id",
            Long.class,
            schedule,
            mission,
            group,
            userId);
    long completion =
        jdbc.queryForObject(
            "INSERT INTO mission_completion (attempt_id, mission_schedule_id, mission_id,"
                + " season_id, season_week_id, city_id, group_id, submitted_by, completed_at,"
                + " difficulty, points, back_photo_url, face_count)"
                + " VALUES (?, ?, ?, ?, ?, ?, ?, ?, now(), ?, 1, 'zt.jpg', 2) RETURNING id",
            Long.class,
            attempt,
            schedule,
            mission,
            season,
            week,
            city,
            group,
            userId,
            slot);
    stamps.award(
        new StampApi.Award(
            completion, mission, city, season, week, "ZT", Instant.now(), List.of(userId)));
  }
}
