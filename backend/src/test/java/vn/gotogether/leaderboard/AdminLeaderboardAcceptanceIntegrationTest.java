package vn.gotogether.leaderboard;

import static org.springframework.security.test.web.servlet.setup.SecurityMockMvcConfigurers.springSecurity;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.sql.Timestamp;
import java.time.Instant;
import java.time.LocalDate;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.context.WebApplicationContext;
import vn.gotogether.auth.service.JwtService;
import vn.gotogether.shared.security.AdminRole;

/** AT phía máy chủ của ADM-27 Bảng xếp hạng qua API thật. Rollback sau test. */
@SpringBootTest
@Transactional
class AdminLeaderboardAcceptanceIntegrationTest {

  @Autowired WebApplicationContext context;
  @Autowired JdbcTemplate jdbc;
  @Autowired JwtService jwtService;

  MockMvc mvc;
  long city;
  long season;
  int sequence;
  final java.util.Map<String, Integer> slotsUsed = new java.util.HashMap<>();

  @BeforeEach
  void setUp() {
    mvc = MockMvcBuilders.webAppContextSetup(context).apply(springSecurity()).build();
    city =
        id(
            "INSERT INTO city (code, name, short_name, created_at)"
                + " VALUES ('ZT-LB', 'ZT Leaderboard', 'ZT', now()) RETURNING id");
    LocalDate start = LocalDate.now().minusDays(8);
    season =
        id(
            "INSERT INTO season (city_id, name, start_date, end_date, published_at)"
                + " VALUES (?, 'ZT chạy', ?, ?, now()) RETURNING id",
            city,
            start,
            start.plusDays(27));
    for (int no = 1; no <= 4; no++) {
      jdbc.update(
          "INSERT INTO season_week (season_id, week_no, start_at, end_at)"
              + " VALUES (?, ?, now() + make_interval(days => ?), now() + make_interval(days => ?))",
          season,
          no,
          (no - 2) * 7 - 1,
          (no - 1) * 7 - 1);
    }
  }

  @Test
  void AT01_ADM27_3NhomGhiDiem_nhomBangDiemDatSomHonDungTruoc_theoQD59() throws Exception {
    long a = group("ZT nhóm A", 3);
    long b = group("ZT nhóm B", 3);
    long c = group("ZT nhóm C", 1);
    Instant now = Instant.now();
    // A và B cùng 3 điểm (nhiệm vụ Khó); B đạt sớm hơn
    complete(a, "HARD", 3, now.minusSeconds(600));
    complete(b, "HARD", 3, now.minusSeconds(7200));
    complete(c, "EASY", 1, now.minusSeconds(60));

    board(admin(AdminRole.ADMIN))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.totalItems").value(3))
        .andExpect(jsonPath("$.items.length()").value(3))
        .andExpect(jsonPath("$.items[0].name").value("ZT nhóm B"))
        .andExpect(jsonPath("$.items[0].rank").value(1))
        .andExpect(jsonPath("$.items[1].name").value("ZT nhóm A"))
        .andExpect(jsonPath("$.items[1].rank").value(2))
        .andExpect(jsonPath("$.items[2].name").value("ZT nhóm C"))
        .andExpect(jsonPath("$.items[2].rank").value(3));
  }

  @Test
  void AT02_ADM27_nhomVuaGiaiTanKhongConTrongBang_cacNhomDuoiLenHang() throws Exception {
    long a = group("ZT nhóm A", 5);
    long b = group("ZT nhóm B", 3);
    long c = group("ZT nhóm C", 1);
    Instant now = Instant.now();
    complete(a, "HARD", 3, now.minusSeconds(900));
    complete(a, "MEDIUM", 2, now.minusSeconds(800));
    complete(b, "HARD", 3, now.minusSeconds(700));
    complete(c, "EASY", 1, now.minusSeconds(600));
    String token = admin(AdminRole.ADMIN);

    board(token)
        .andExpect(jsonPath("$.items[0].name").value("ZT nhóm A"))
        .andExpect(jsonPath("$.items[2].name").value("ZT nhóm C"))
        .andExpect(jsonPath("$.items[2].rank").value(3));

    jdbc.update(
        "UPDATE player_group SET status = 'DISSOLVED', dissolved_at = now() - interval '1 minute'"
            + " WHERE id = ?",
        a);

    board(token)
        .andExpect(jsonPath("$.totalItems").value(2))
        .andExpect(jsonPath("$.items[0].name").value("ZT nhóm B"))
        .andExpect(jsonPath("$.items[0].rank").value(1))
        .andExpect(jsonPath("$.items[1].name").value("ZT nhóm C"))
        .andExpect(jsonPath("$.items[1].rank").value(2));
  }

  @Test
  void AT03_ADM27_muaDaChot_thanhVienRoiNhomSauKhiKetThucVanHienTaiLucKetThuc() throws Exception {
    long ended = endedFinalizedSeason();
    long leader = user("ZT trưởng");
    long stays = user("ZT ở lại");
    long leaves = user("ZT rời sau");
    long joinsLater = user("ZT vào sau");
    long g = group("ZT nhóm chốt", leader);
    Instant joined = Instant.now().minusSeconds(86400L * 40);
    member(g, leader, "LEADER", joined, null);
    member(g, stays, "MEMBER", joined, null);
    // Mùa kết thúc cách đây 20 ngày; thành viên này rời sau đó
    member(g, leaves, "MEMBER", joined, Instant.now().minusSeconds(86400L * 5));
    // Vào nhóm sau khi mùa kết thúc: không thuộc bảng của mùa này
    member(g, joinsLater, "MEMBER", Instant.now().minusSeconds(86400L * 3), null);
    jdbc.update(
        "INSERT INTO leaderboard_snapshot (season_id, city_id, group_id, group_name, rank_no,"
            + " points, points_reached_at, hard_count, group_created_at, completion_count,"
            + " finalized_at) VALUES (?, ?, ?, 'ZT nhóm chốt', 1, 7, now(), 1, now(), 3, now())",
        ended,
        city,
        g);

    mvc.perform(
            get("/admin/leaderboard")
                .header("Authorization", "Bearer " + admin(AdminRole.ADMIN))
                .param("cityId", String.valueOf(city))
                .param("seasonId", String.valueOf(ended)))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.items[0].rank").value(1))
        .andExpect(jsonPath("$.items[0].points").value(7))
        .andExpect(jsonPath("$.items[0].members.length()").value(3))
        .andExpect(jsonPath("$.items[0].members[?(@.name=='ZT rời sau')]").isNotEmpty())
        .andExpect(jsonPath("$.items[0].members[?(@.name=='ZT vào sau')]").isEmpty())
        // BR-08: mùa đã kết thúc không đánh dấu trưởng nhóm
        .andExpect(jsonPath("$.items[0].members[?(@.leader==true)]").isEmpty());
  }

  @Test
  void AT04_ADM27_vaiTroNoiDungGoiApiBiTuChoi_vaiTroKiemDuyetXemDuoc() throws Exception {
    board(admin(AdminRole.CONTENT)).andExpect(status().isForbidden());
    board(admin(AdminRole.MODERATOR)).andExpect(status().isOk());
    mvc.perform(get("/admin/leaderboard")).andExpect(status().isUnauthorized());
  }

  // ---------- Dữ liệu ----------

  private ResultActions board(String token) throws Exception {
    return mvc.perform(
        get("/admin/leaderboard")
            .header("Authorization", "Bearer " + token)
            .param("cityId", String.valueOf(city))
            .param("seasonId", String.valueOf(season)));
  }

  private String admin(AdminRole role) {
    long adminId =
        id(
            "INSERT INTO admin_account (email, full_name, role, status) VALUES (?, 'Test', ?,"
                + " 'ACTIVE') RETURNING id",
            "zt-lb-" + role + ++sequence + "@test.invalid",
            role.name());
    Instant now = Instant.now();
    long session =
        id(
            "INSERT INTO admin_session (admin_id, token_hash, last_activity_at, expires_at)"
                + " VALUES (?, gen_random_uuid()::text, ?, ?) RETURNING id",
            adminId,
            Timestamp.from(now),
            Timestamp.from(now.plusSeconds(3600)));
    return jwtService.issueAdminToken(adminId, session, role, null, now.plusSeconds(3600)).value();
  }

  private long endedFinalizedSeason() {
    LocalDate end = LocalDate.now().minusDays(20);
    long ended =
        id(
            "INSERT INTO season (city_id, name, start_date, end_date, published_at, finalized_at)"
                + " VALUES (?, 'ZT đã chốt', ?, ?, now() - interval '60 days', now() - interval"
                + " '18 days') RETURNING id",
            city,
            end.minusDays(27),
            end);
    for (int no = 1; no <= 4; no++) {
      jdbc.update(
          "INSERT INTO season_week (season_id, week_no, start_at, end_at)"
              + " VALUES (?, ?, ?::date + 0, ?::date + 7)",
          ended,
          no,
          end.minusDays(27).plusDays(7L * (no - 1)),
          end.minusDays(27).plusDays(7L * (no - 1)));
    }
    return ended;
  }

  private long user(String displayName) {
    return id(
        "INSERT INTO app_user (username, display_name, status) VALUES (?, ?, 'ACTIVE')"
            + " RETURNING id",
        "zt_lb_" + ++sequence,
        displayName);
  }

  private long group(String name, int ageDays) {
    long leader = user("ZT trưởng " + name);
    long group =
        id(
            "INSERT INTO player_group (city_id, name, invite_code, leader_user_id, created_at)"
                + " VALUES (?, ?, ?, ?, now() - make_interval(days => ?)) RETURNING id",
            city,
            name,
            "ZTL" + String.format("%03d", ++sequence),
            leader,
            ageDays);
    return group;
  }

  private long group(String name, long leader) {
    return id(
        "INSERT INTO player_group (city_id, name, invite_code, leader_user_id, created_at)"
            + " VALUES (?, ?, ?, ?, now() - interval '30 days') RETURNING id",
        city,
        name,
        "ZTL" + String.format("%03d", ++sequence),
        leader);
  }

  private void member(long group, long user, String role, Instant joinedAt, Instant leftAt) {
    jdbc.update(
        "INSERT INTO group_member (group_id, user_id, city_id, role, joined_at, left_at,"
            + " leave_reason) VALUES (?, ?, ?, ?, ?, ?, ?)",
        group,
        user,
        city,
        role,
        Timestamp.from(joinedAt),
        leftAt == null ? null : Timestamp.from(leftAt),
        leftAt == null ? null : "LEFT");
  }

  private void complete(long group, String difficulty, int points, Instant at) {
    // Mỗi tuần chỉ có 1 ô cho mỗi độ khó: mỗi lần hoàn thành dùng một tuần khác
    int weekNo = slotsUsed.merge(difficulty, 1, Integer::sum);
    long week =
        id("SELECT id FROM season_week WHERE season_id = ? AND week_no = ?", season, weekNo);
    long sender = id("SELECT leader_user_id FROM player_group WHERE id = ?", group);
    long mission =
        id(
            "INSERT INTO mission (code, city_id, title, description, mission_type, difficulty,"
                + " status) VALUES (?, ?, 'X', 'x', 'CITY_FREE', ?, 'READY') RETURNING id",
            "ZT-L" + ++sequence,
            city,
            difficulty);
    long schedule =
        id(
            "INSERT INTO mission_schedule (season_id, season_week_id, city_id, slot, mission_id)"
                + " VALUES (?, ?, ?, ?, ?) RETURNING id",
            season,
            week,
            city,
            difficulty,
            mission);
    long attempt =
        id(
            "INSERT INTO mission_attempt (mission_schedule_id, mission_id, group_id, user_id,"
                + " submit_deadline_at) VALUES (?, ?, ?, ?, now()) RETURNING id",
            schedule,
            mission,
            group,
            sender);
    jdbc.update(
        "INSERT INTO mission_completion (attempt_id, mission_schedule_id, mission_id, season_id,"
            + " season_week_id, city_id, group_id, submitted_by, completed_at, difficulty, points,"
            + " back_photo_url, face_count)"
            + " VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'zt.jpg', 2)",
        attempt,
        schedule,
        mission,
        season,
        week,
        city,
        group,
        sender,
        Timestamp.from(at),
        difficulty,
        points);
  }

  private long id(String sql, Object... args) {
    return jdbc.queryForObject(sql, Long.class, args);
  }
}
