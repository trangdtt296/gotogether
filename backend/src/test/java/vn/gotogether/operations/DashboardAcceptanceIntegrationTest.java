package vn.gotogether.operations;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.contains;
import static org.hamcrest.Matchers.hasItem;
import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.nullValue;
import static org.springframework.security.test.web.servlet.setup.SecurityMockMvcConfigurers.springSecurity;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.sql.Timestamp;
import java.time.Instant;
import java.time.LocalDate;
import java.util.Collections;
import java.util.concurrent.ThreadLocalRandom;
import java.util.zip.ZipEntry;
import java.util.zip.ZipFile;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.context.WebApplicationContext;
import org.springframework.web.util.HtmlUtils;
import vn.gotogether.auth.service.JwtService;
import vn.gotogether.operations.service.DashboardCache;
import vn.gotogether.shared.security.AdminRole;

/** Dashboard (ADM-02): mùa thử 05/10/2020 – 27/12/2020 của một thành phố riêng. */
@SpringBootTest
@Transactional
class DashboardAcceptanceIntegrationTest {

  private static final String DEC = "2020-12-10T05:00:00Z";

  @Autowired WebApplicationContext context;
  @Autowired JdbcTemplate jdbc;
  @Autowired JwtService jwtService;
  @Autowired DashboardCache cache;

  final int seed = ThreadLocalRandom.current().nextInt(100_000, 999_999);
  int sequence;
  MockMvc mvc;
  String admin;
  long city;
  long season;
  long[] schedules;

  @BeforeEach
  void setUp() {
    cache.clear();
    mvc = MockMvcBuilders.webAppContextSetup(context).apply(springSecurity()).build();
    admin = token(AdminRole.ADMIN);
    city =
        id(
            "INSERT INTO city (code, name, short_name, created_at)"
                + " VALUES (?, 'ZT02', 'ZT', now()) RETURNING id",
            "X" + seed);
    season = season(LocalDate.of(2020, 10, 5));
    schedules = new long[] {schedule("EASY"), schedule("MEDIUM"), schedule("HARD")};
  }

  @AfterEach
  void clearCache() {
    // Test rollback nên không để kết quả đã tính lọt sang test khác
    cache.clear();
  }

  @Test
  void AT_01_ADM02_50NhomHoatDong21NhomTu2Luot_ra42PhanTramDatNguong() throws Exception {
    for (int i = 0; i < 50; i++) {
      long group = group(2);
      complete(group, 0, DEC);
      if (i < 21) {
        complete(group, 1, DEC);
      }
    }
    dashboard("2020-12")
        .andExpect(jsonPath("$.targetPercent").value(40))
        .andExpect(jsonPath("$.trend[-1].month").value("2020-12"))
        .andExpect(jsonPath("$.trend[-1].activeGroups").value(50))
        .andExpect(jsonPath("$.trend[-1].achievedGroups").value(21))
        .andExpect(jsonPath("$.trend[-1].ratePercent").value(42.0))
        .andExpect(jsonPath("$.trend[-1].reached").value(true))
        .andExpect(jsonPath("$.completions").value(71));
  }

  @Test
  void AT_02_ADM02_luotBiHuy_tinhLaiThiKhongConDem() throws Exception {
    long group = group(2);
    complete(group, 0, DEC);
    long cancelled = complete(group, 1, DEC);
    dashboard("2020-12").andExpect(jsonPath("$.trend[-1].achievedGroups").value(1));

    jdbc.update("UPDATE mission_completion SET status = 'CANCELLED' WHERE id = ?", cancelled);
    // BR-04: trong 5 phút dùng lại kết quả cũ
    dashboard("2020-12").andExpect(jsonPath("$.trend[-1].achievedGroups").value(1));
    cache.clear();
    dashboard("2020-12")
        .andExpect(jsonPath("$.trend[-1].achievedGroups").value(0))
        .andExpect(jsonPath("$.trend[-1].ratePercent").value(0.0))
        .andExpect(jsonPath("$.completions").value(1))
        .andExpect(jsonPath("$.attemptedMissions").value(2))
        .andExpect(jsonPath("$.completedMissions").value(1));
  }

  @Test
  void BR_01_ADM02_demThanhVienTrongThang_keCaNhomGiaiTanSauDo() throws Exception {
    complete(group(1), 0, DEC);
    long dissolved = group(2);
    complete(dissolved, 0, DEC);
    jdbc.update(
        "UPDATE group_member SET left_at = '2021-01-05T00:00:00Z' WHERE group_id = ?", dissolved);
    long leftBefore = group(2);
    complete(leftBefore, 0, DEC);
    jdbc.update(
        "UPDATE group_member SET left_at = '2020-11-20T00:00:00Z'"
            + " WHERE group_id = ? AND role = 'MEMBER'",
        leftBefore);

    dashboard("2020-12").andExpect(jsonPath("$.trend[-1].activeGroups").value(1));
  }

  @Test
  void BR_02_ADM02_thangTheoGioVietNam_vaXuHuongTrongMua() throws Exception {
    long group = group(2);
    // 00:30 ngày 01/12 giờ Việt Nam
    complete(group, 0, "2020-11-30T17:30:00Z");
    complete(group, 1, "2020-11-30T16:30:00Z");
    dashboard("2020-12")
        .andExpect(jsonPath("$.months", contains("2020-12", "2020-11", "2020-10")))
        .andExpect(jsonPath("$.trend", hasSize(3)))
        .andExpect(jsonPath("$.trend[0].ratePercent").value(nullValue()))
        .andExpect(jsonPath("$.trend[1].activeGroups").value(1))
        .andExpect(jsonPath("$.trend[2].activeGroups").value(1));
  }

  @Test
  void luongChinh3_ADM02_nhomHoatDongTheoTuanChoi() throws Exception {
    complete(group(2), 0, DEC);
    complete(group(1), 0, DEC);
    dashboard("2020-12")
        // Mùa bắt đầu Thứ Hai 05/10: các tuần có ngày trong tháng 12
        .andExpect(
            jsonPath(
                "$.weeks[*].startDate",
                contains("2020-11-30", "2020-12-07", "2020-12-14", "2020-12-21")))
        .andExpect(jsonPath("$.weeks[*].groups", contains(0, 2, 0, 0)))
        .andExpect(jsonPath("$.previousWeekGroups").value(0));
    dashboard("2020-10").andExpect(jsonPath("$.weeks[0].startDate").value("2020-10-05"));
  }

  @Test
  void BR_03_ADM02_oDuoi5Nguoi_khongTraSoThat() throws Exception {
    for (int i = 0; i < 6; i++) {
      profile(2000, "MALE");
    }
    profile(2000, "FEMALE");
    profile(1980, "UNDISCLOSED");
    dashboard("2020-12")
        .andExpect(jsonPath("$.newUsers").value(8))
        .andExpect(jsonPath("$.ages", hasSize(5)))
        .andExpect(jsonPath("$.ages[1].label").value("19–22"))
        .andExpect(jsonPath("$.ages[1].male").value(6))
        .andExpect(jsonPath("$.ages[1].female").value(nullValue()))
        .andExpect(jsonPath("$.ages[1].other").value(0))
        .andExpect(jsonPath("$.ages[4].other").value(nullValue()));
  }

  @Test
  void STT_3_ADM02_soThangTruoc_thangDauMuaThiKhongCo() throws Exception {
    long group = group(2);
    complete(group, 0, "2020-11-10T03:00:00Z");
    complete(group, 1, DEC);
    dashboard("2020-12")
        .andExpect(jsonPath("$.completions").value(1))
        .andExpect(jsonPath("$.previousCompletions").value(1))
        .andExpect(jsonPath("$.previousNewUsers").value(0));
    dashboard("2020-10")
        .andExpect(jsonPath("$.previousCompletions").value(nullValue()))
        .andExpect(jsonPath("$.previousNewUsers").value(nullValue()));
  }

  @Test
  void E1_ADM02_chuaCoLuot_khongTraSoKhong() throws Exception {
    dashboard("2020-12")
        .andExpect(jsonPath("$.trend[-1].ratePercent").value(nullValue()))
        .andExpect(jsonPath("$.trend[-1].reached").value(false))
        .andExpect(jsonPath("$.ages", hasSize(0)));
  }

  @Test
  void AC_01_ADM02_tatCaThanhPho_gopMoiMua() throws Exception {
    long group = group(2);
    complete(group, 0, DEC);
    call(admin, "/admin/dashboard?month=2020-12&seasonId=" + season)
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.cityId").value(nullValue()))
        .andExpect(jsonPath("$.seasonId").value(nullValue()))
        .andExpect(jsonPath("$.seasons", hasSize(0)))
        .andExpect(jsonPath("$.months", hasItem("2020-12")))
        .andExpect(jsonPath("$.trend[-1].activeGroups").value(1));
    // Thành phố không có mùa mới hơn: mặc định mùa mới nhất, tháng cuối của mùa
    call(admin, "/admin/dashboard?cityId=" + city)
        .andExpect(jsonPath("$.seasonId").value(season))
        .andExpect(jsonPath("$.month").value("2020-12"));
  }

  @Test
  void AC_03_ADM02_xuatExcelDungBoLoc(@TempDir Path dir) throws Exception {
    complete(group(2), 0, DEC);
    byte[] file =
        call(admin, "/admin/dashboard/export?cityId=" + city + "&month=2020-12")
            .andExpect(status().isOk())
            .andExpect(
                header()
                    .string(
                        "Content-Disposition",
                        "attachment; filename=\"gotogether-dashboard-2020-12.xlsx\""))
            .andReturn()
            .getResponse()
            .getContentAsByteArray();
    Path path = Files.write(dir.resolve("dashboard.xlsx"), file);
    StringBuilder xml = new StringBuilder();
    try (ZipFile zip = new ZipFile(path.toFile())) {
      for (ZipEntry e : Collections.list(zip.entries())) {
        xml.append(new String(zip.getInputStream(e).readAllBytes(), StandardCharsets.UTF_8));
      }
    }
    // Thư viện ghi chữ có dấu thành mã ký tự XML
    assertThat(HtmlUtils.htmlUnescape(xml.toString()))
        .contains("Tổng quan", "ZT02", "12/2020", "Nhóm hoạt động theo tuần");
  }

  @Test
  void ADM02_noiDungKiemDuyetChiXem_khongXuatDuoc() throws Exception {
    for (AdminRole role : new AdminRole[] {AdminRole.CONTENT, AdminRole.MODERATOR}) {
      String token = token(role);
      call(token, "/admin/dashboard").andExpect(status().isOk());
      call(token, "/admin/dashboard/export").andExpect(status().isForbidden());
    }
  }

  // ---------- Dữ liệu và gọi API ----------

  private ResultActions dashboard(String month) throws Exception {
    return call(
            admin, "/admin/dashboard?cityId=" + city + "&seasonId=" + season + "&month=" + month)
        .andExpect(status().isOk());
  }

  private ResultActions call(String token, String url) throws Exception {
    return mvc.perform(get(url).header("Authorization", "Bearer " + token));
  }

  private long season(LocalDate start) {
    return id(
        "INSERT INTO season (city_id, name, start_date, end_date, published_at)"
            + " VALUES (?, 'ZT mùa', ?, ?, now()) RETURNING id",
        city,
        start,
        start.plusDays(83));
  }

  private long schedule(String slot) {
    if (sequence == 0) {
      jdbc.update(
          "INSERT INTO season_week (season_id, week_no, start_at, end_at)"
              + " VALUES (?, 1, '2020-10-04T17:00:00Z', '2020-10-11T16:59:59Z')",
          season);
    }
    long mission =
        id(
            "INSERT INTO mission (code, city_id, title, description, mission_type, difficulty,"
                + " status) VALUES (?, ?, 'ZT', 'x', 'CITY_FREE', ?, 'READY') RETURNING id",
            "ZT-" + seed + sequence++,
            city,
            slot);
    return id(
        "INSERT INTO mission_schedule (season_id, season_week_id, city_id, slot, mission_id)"
            + " VALUES (?, (SELECT id FROM season_week WHERE season_id = ?), ?, ?, ?)"
            + " RETURNING id",
        season,
        season,
        city,
        slot,
        mission);
  }

  private long group(int members) {
    long group = 0;
    for (int i = 0; i < members; i++) {
      long user =
          id(
              "INSERT INTO app_user (username, display_name, status)"
                  + " VALUES (?, 'ZT', 'ACTIVE') RETURNING id",
              "zt02." + seed + "." + sequence++);
      if (i == 0) {
        group =
            id(
                "INSERT INTO player_group (city_id, name, invite_code, leader_user_id)"
                    + " VALUES (?, 'ZT', ?, ?) RETURNING id",
                city,
                "%06d".formatted((seed + sequence) % 1_000_000),
                user);
      }
      jdbc.update(
          "INSERT INTO group_member (group_id, city_id, user_id, role, joined_at)"
              + " VALUES (?, ?, ?, ?, '2020-10-06T00:00:00Z')",
          group,
          city,
          user,
          i == 0 ? "LEADER" : "MEMBER");
    }
    return group;
  }

  private long complete(long group, int slot, String at) {
    Timestamp time = Timestamp.from(Instant.parse(at));
    long attempt =
        id(
            "INSERT INTO mission_attempt (mission_schedule_id, mission_id, group_id, user_id,"
                + " checkin_at, submit_deadline_at, status)"
                + " SELECT s.id, s.mission_id, g.id, g.leader_user_id, ?, ?, 'COMPLETED'"
                + " FROM mission_schedule s, player_group g WHERE s.id = ? AND g.id = ?"
                + " RETURNING id",
            time,
            time,
            schedules[slot],
            group);
    return id(
        "INSERT INTO mission_completion (attempt_id, mission_schedule_id, mission_id, season_id,"
            + " season_week_id, city_id, group_id, submitted_by, completed_at, difficulty, points,"
            + " back_photo_url, face_count)"
            + " SELECT a.id, s.id, s.mission_id, s.season_id, s.season_week_id, s.city_id,"
            + " a.group_id, a.user_id, a.checkin_at, s.slot, 1, 'zt.jpg', 2"
            + " FROM mission_attempt a JOIN mission_schedule s ON s.id = a.mission_schedule_id"
            + " WHERE a.id = ? RETURNING id",
        attempt);
  }

  private void profile(int birthYear, String gender) {
    jdbc.update(
        "INSERT INTO app_user (username, display_name, status, birth_year, gender, main_city_id,"
            + " profile_completed_at) VALUES (?, 'ZT', 'ACTIVE', ?, ?, ?, '2020-12-03T00:00:00Z')",
        "zt02." + seed + "." + sequence++,
        birthYear,
        gender,
        city);
  }

  private long id(String sql, Object... args) {
    return jdbc.queryForObject(sql, Long.class, args);
  }

  private String token(AdminRole role) {
    long account =
        id(
            "INSERT INTO admin_account (email, full_name, role, status, password_hash)"
                + " VALUES (?, 'Lan', ?, 'ACTIVE', 'x') RETURNING id",
            "zt02-" + seed + "-" + role + "@test.invalid",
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
}
