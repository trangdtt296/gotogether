package vn.gotogether.moderation;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.hasSize;
import static org.mockito.Mockito.when;
import static org.springframework.security.test.web.servlet.setup.SecurityMockMvcConfigurers.springSecurity;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.io.ByteArrayInputStream;
import java.sql.Timestamp;
import java.time.Instant;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ThreadLocalRandom;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.context.WebApplicationContext;
import vn.gotogether.auth.service.JwtService;
import vn.gotogether.shared.security.AdminRole;
import vn.gotogether.shared.storage.FileStorage;

/**
 * Tiêu chí nghiệm thu phía máy chủ của ADM-17. Chạy qua API và database {@code gotogether_dev}, mỗi
 * test rollback.
 */
@SpringBootTest
@Transactional
class AdminGroupAcceptanceIntegrationTest {

  private static final String REASON = "Tên nhóm phản cảm";

  @Autowired WebApplicationContext context;
  @Autowired JdbcTemplate jdbc;
  @Autowired JwtService jwtService;
  @MockitoBean FileStorage storage;

  final int seed = ThreadLocalRandom.current().nextInt(100_000, 999_999);
  int sequence;
  MockMvc mvc;
  String moderator;
  long city;
  long season;
  long week;
  long leader;
  long member;
  long group;

  @BeforeEach
  void setUp() {
    mvc = MockMvcBuilders.webAppContextSetup(context).apply(springSecurity()).build();
    moderator = token(AdminRole.MODERATOR);
    city =
        id(
            "INSERT INTO city (code, name, short_name, created_at)"
                + " VALUES (?, 'ZT17', 'ZT', now()) RETURNING id",
            "X" + seed);
    LocalDate start = LocalDate.now().minusDays(1);
    season =
        id(
            "INSERT INTO season (city_id, name, start_date, end_date, published_at)"
                + " VALUES (?, 'ZT mùa', ?, ?, now()) RETURNING id",
            city,
            start,
            start.plusDays(27));
    week =
        id(
            "INSERT INTO season_week (season_id, week_no, start_at, end_at)"
                + " VALUES (?, 1, now() - interval '1 day', now() + interval '6 days')"
                + " RETURNING id",
            season);
    leader = user("Minh Anh");
    member = user("Quang Huy");
    group =
        id(
            "INSERT INTO player_group (city_id, name, invite_code, leader_user_id, avatar_url)"
                + " VALUES (?, ?, ?, ?, 'group-avatars/zt.jpg') RETURNING id",
            city,
            name(),
            "" + seed,
            leader);
    join(leader, "LEADER");
    join(member, "MEMBER");
  }

  // ---------- Tra cứu ----------

  @Test
  void luongChinh1_ADM17_timTheoTenMaNhomThanhPho() throws Exception {
    for (String q : List.of(name().toLowerCase(), "zt gio " + seed, "" + seed, " " + seed + " ")) {
      search(q, null)
          .andExpect(jsonPath("$.items[0].id").value(group))
          .andExpect(jsonPath("$.items[0].memberCount").value(2))
          .andExpect(jsonPath("$.items[0].leaderName").value("Minh Anh"));
    }
    search("", city).andExpect(jsonPath("$.totalItems").value(1));
    search(name(), city + 1).andExpect(jsonPath("$.totalItems").value(0));
    search("%" + seed + "%", null).andExpect(jsonPath("$.totalItems").value(0));
  }

  @Test
  void luongChinh2_ADM17_chiTietCoThanhVienDiemHangLuotVaYeuCauCho() throws Exception {
    long completion = complete();
    long requester = user("Thu");
    jdbc.update(
        "INSERT INTO group_join_request (group_id, user_id, city_id) VALUES (?, ?, ?)",
        group,
        requester,
        city);

    detail()
        .andExpect(jsonPath("$.status").value("ACTIVE"))
        .andExpect(jsonPath("$.inviteCode").value("" + seed))
        .andExpect(jsonPath("$.pendingRequestCount").value(1))
        .andExpect(jsonPath("$.seasonPoints").value(2))
        .andExpect(jsonPath("$.seasonRank").value(1))
        .andExpect(jsonPath("$.completionCount").value(1))
        .andExpect(jsonPath("$.stampCount").value(1))
        .andExpect(jsonPath("$.members", hasSize(2)))
        .andExpect(jsonPath("$.members[0].userId").value(leader))
        .andExpect(jsonPath("$.members[0].leader").value(true))
        .andExpect(jsonPath("$.members[0].completionCount").value(1))
        .andExpect(jsonPath("$.members[1].completionCount").value(0));
    call(moderator, get("/admin/groups/{id}/completions", group))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.totalItems").value(1))
        .andExpect(jsonPath("$.items[0].completionId").value(completion))
        .andExpect(jsonPath("$.items[0].stampCount").value(1));
  }

  @Test
  void AT_01_ADM17_nhomDaGiaiTan_vanThayHangDaChot_khongSuaDuoc() throws Exception {
    jdbc.update(
        "INSERT INTO leaderboard_snapshot (season_id, city_id, group_id, group_name, rank_no,"
            + " points, points_reached_at, hard_count, group_created_at, completion_count,"
            + " finalized_at) VALUES (?, ?, ?, 'ZT tên cũ', 3, 18, now(), 0, now(), 9, now())",
        season,
        city,
        group);
    jdbc.update(
        "UPDATE group_member SET left_at = now(), leave_reason = 'DISSOLVED' WHERE group_id = ?",
        group);
    jdbc.update(
        "UPDATE player_group SET status = 'DISSOLVED', dissolved_at = now() WHERE id = ?", group);

    detail()
        .andExpect(jsonPath("$.status").value("DISSOLVED"))
        .andExpect(jsonPath("$.dissolvedAt").exists())
        .andExpect(jsonPath("$.seasonRank").doesNotExist())
        .andExpect(jsonPath("$.finalRanks[0].rank").value(3))
        .andExpect(jsonPath("$.finalRanks[0].points").value(18))
        .andExpect(jsonPath("$.finalRanks[0].groupName").value("ZT tên cũ"))
        .andExpect(jsonPath("$.members", hasSize(2)));
    rename("Tên mới", REASON).andExpect(status().isConflict());
    hideAvatar(REASON).andExpect(status().isConflict());
  }

  // ---------- Xử lý vi phạm ----------

  @Test
  void AT_02_ADM17_datLaiTen_baoTruongNhom_ghiNhatKyTenCuTenMoi() throws Exception {
    rename("  Nhóm Đi Bộ ", REASON)
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.name").value("Nhóm Đi Bộ"));

    // APP-39 BR-05: luôn gửi, chỉ trưởng nhóm nhận, mở APP-16
    Map<String, Object> n = notification(leader);
    assertThat(n)
        .containsEntry("notif_type", "MSG-39-13")
        .containsEntry("category", "ALWAYS")
        .containsEntry("route", "/groups/" + group + "/manage")
        .containsEntry(
            "body", "Tên nhóm " + name() + " vi phạm quy định nên đã đổi thành Nhóm Đi Bộ.");
    assertThat(notificationCount(member)).isZero();
    assertThat(
            jdbc.queryForMap(
                "SELECT before_value #>> '{}' AS old, after_value #>> '{}' AS new, reason"
                    + " FROM admin_audit_log WHERE action = 'GROUP_RENAME' AND target_id = ?",
                String.valueOf(group)))
        .containsEntry("old", name())
        .containsEntry("new", "Nhóm Đi Bộ")
        .containsEntry("reason", REASON);
    assertThat(actions()).containsExactly("RENAME_GROUP");
  }

  @Test
  void AT_03_ADM17_anAnhNhom_baoTruongNhom_anLanHaiBaoDangDungAnhMacDinh() throws Exception {
    hideAvatar(REASON)
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.avatarHidden").value(true))
        .andExpect(jsonPath("$.avatarUrl").doesNotExist());

    assertThat(notification(leader))
        .containsEntry("notif_type", "MSG-39-14")
        .containsEntry("category", "ALWAYS")
        .containsEntry("body", "Ảnh nhóm " + name() + " vi phạm quy định nên đã bị ẩn.");
    assertThat(actions()).containsExactly("HIDE_GROUP_AVATAR");
    hideAvatar(REASON).andExpect(status().isConflict());
    assertThat(notificationCount(leader)).isEqualTo(1);
  }

  @Test
  void V_01_ADM17_tenSaiQuyTacHoacCoTuCam_traMsgA17_02() throws Exception {
    String banned = "ztcam" + seed;
    jdbc.update("INSERT INTO word_list_entry (list_type, word) VALUES ('BANNED_WORD', ?)", banned);
    for (String bad : List.of("", " A ", "a".repeat(31), "Nhóm " + banned)) {
      rename(bad, REASON)
          .andExpect(status().isBadRequest())
          .andExpect(jsonPath("$.code").value("MSG-A17-02"));
    }
    rename(name(), REASON).andExpect(status().isConflict());
    assertThat(notificationCount(leader)).isZero();
  }

  @Test
  void V_02_ADM17_lyDoSaiDoDai_traMsgA17_03() throws Exception {
    for (String reason : List.of("", "Ngắn quá", "a".repeat(301))) {
      for (ResultActions r : List.of(rename("Tên mới", reason), hideAvatar(reason))) {
        r.andExpect(status().isBadRequest()).andExpect(jsonPath("$.code").value("MSG-A17-03"));
      }
    }
  }

  @Test
  void quyen_ADM17_vaiTroNoiDungKhongVaoDuoc() throws Exception {
    String content = token(AdminRole.CONTENT);
    for (String path : List.of("/admin/groups", "/admin/groups/cities", "/admin/groups/" + group)) {
      call(content, get(path)).andExpect(status().isForbidden());
      call(moderator, get(path)).andExpect(status().isOk());
    }
    call(moderator, get("/admin/groups/{id}", Long.MAX_VALUE)).andExpect(status().isNotFound());
  }

  @Test
  void AT_04_ADM17_xemAnhKepCuaLuot_anhDaAnHoacSaiNhomThiKhongTra() throws Exception {
    byte[] bytes = {1, 2, 3};
    when(storage.read("zt.jpg")).thenAnswer(i -> new ByteArrayInputStream(bytes));
    long completion = complete();
    String path = "/admin/groups/{id}/completions/{c}/photo";

    call(moderator, get(path, group, completion))
        .andExpect(status().isOk())
        .andExpect(content().contentType("image/jpeg"))
        .andExpect(header().string("Cache-Control", "no-store"))
        .andExpect(content().bytes(bytes));
    call(moderator, get(path, group + 1, completion)).andExpect(status().isNotFound());
    call(token(AdminRole.CONTENT), get(path, group, completion)).andExpect(status().isForbidden());

    jdbc.update("UPDATE mission_completion SET photo_hidden = TRUE WHERE id = ?", completion);
    call(moderator, get(path, group, completion)).andExpect(status().isNotFound());
    call(moderator, get("/admin/groups/{id}/completions", group))
        .andExpect(jsonPath("$.items[0].photoHidden").value(true))
        .andExpect(jsonPath("$.items[0].faceCount").value(2));
  }

  // ---------- Dữ liệu mẫu ----------

  private String name() {
    return "ZT Gió " + seed;
  }

  private long id(String sql, Object... args) {
    return jdbc.queryForObject(sql, Long.class, args);
  }

  private long user(String name) {
    return id(
        "INSERT INTO app_user (username, display_name, status) VALUES (?, ?, 'ACTIVE')"
            + " RETURNING id",
        "zt17." + seed + "." + sequence++,
        name);
  }

  private void join(long user, String role) {
    jdbc.update(
        "INSERT INTO group_member (group_id, city_id, user_id, role) VALUES (?, ?, ?, ?)",
        group,
        city,
        user,
        role);
  }

  /** Một lượt Vừa 2 điểm, chỉ trưởng nhóm tham gia và nhận tem. */
  private long complete() {
    long mission =
        id(
            "INSERT INTO mission (code, city_id, title, description, mission_type, difficulty,"
                + " status) VALUES (?, ?, 'ZT', 'x', 'CITY_FREE', 'MEDIUM', 'READY') RETURNING id",
            "ZT-" + seed,
            city);
    long schedule =
        id(
            "INSERT INTO mission_schedule (season_id, season_week_id, city_id, slot, mission_id)"
                + " VALUES (?, ?, ?, 'MEDIUM', ?) RETURNING id",
            season,
            week,
            city,
            mission);
    long attempt =
        id(
            "INSERT INTO mission_attempt (mission_schedule_id, mission_id, group_id, user_id,"
                + " submit_deadline_at, status) VALUES (?, ?, ?, ?, now(), 'COMPLETED')"
                + " RETURNING id",
            schedule,
            mission,
            group,
            leader);
    long completion =
        id(
            "INSERT INTO mission_completion (attempt_id, mission_schedule_id, mission_id,"
                + " season_id, season_week_id, city_id, group_id, submitted_by, completed_at,"
                + " difficulty, points, back_photo_url, face_count)"
                + " VALUES (?, ?, ?, ?, ?, ?, ?, ?, now(), 'MEDIUM', 2, 'zt.jpg', 2)"
                + " RETURNING id",
            attempt,
            schedule,
            mission,
            season,
            week,
            city,
            group,
            leader);
    jdbc.update(
        "INSERT INTO completion_participant (completion_id, user_id) VALUES (?, ?)",
        completion,
        leader);
    jdbc.update(
        "INSERT INTO stamp (user_id, mission_id, completion_id, city_id, season_id,"
            + " season_week_id, group_name_snapshot, awarded_at)"
            + " VALUES (?, ?, ?, ?, ?, ?, 'ZT', now())",
        leader,
        mission,
        completion,
        city,
        season,
        week);
    return completion;
  }

  private Map<String, Object> notification(long user) {
    return jdbc.queryForMap(
        "SELECT notif_type, category, body, target_params ->> 'route' AS route"
            + " FROM notification WHERE user_id = ?",
        user);
  }

  private int notificationCount(long user) {
    return jdbc.queryForObject(
        "SELECT count(*) FROM notification WHERE user_id = ?", Integer.class, user);
  }

  private List<String> actions() {
    return jdbc.queryForList(
        "SELECT action FROM moderation_action WHERE target_type = 'GROUP' AND target_id = ?",
        String.class,
        group);
  }

  private String token(AdminRole role) {
    long account =
        id(
            "INSERT INTO admin_account (email, full_name, role, status, password_hash)"
                + " VALUES (?, 'Lan', ?, 'ACTIVE', 'x') RETURNING id",
            "zt17-" + seed + "-" + sequence++ + "@test.invalid",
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
    return mvc.perform(request.header("Authorization", "Bearer " + token));
  }

  private ResultActions search(String q, Long cityId) throws Exception {
    MockHttpServletRequestBuilder request = get("/admin/groups").param("q", q);
    if (cityId != null) {
      request.param("cityId", String.valueOf(cityId));
    }
    return call(moderator, request).andExpect(status().isOk());
  }

  private ResultActions detail() throws Exception {
    return call(moderator, get("/admin/groups/{id}", group)).andExpect(status().isOk());
  }

  private ResultActions rename(String name, String reason) throws Exception {
    return call(
        moderator,
        post("/admin/groups/{id}/rename", group)
            .contentType(MediaType.APPLICATION_JSON)
            .content("{\"name\":\"%s\",\"reason\":\"%s\"}".formatted(name, reason)));
  }

  private ResultActions hideAvatar(String reason) throws Exception {
    return call(
        moderator,
        post("/admin/groups/{id}/hide-avatar", group)
            .contentType(MediaType.APPLICATION_JSON)
            .content("{\"reason\":\"%s\"}".formatted(reason)));
  }
}
