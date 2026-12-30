package vn.gotogether.moderation;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.when;
import static org.springframework.security.test.web.servlet.setup.SecurityMockMvcConfigurers.springSecurity;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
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
import vn.gotogether.leaderboard.service.AdminLeaderboardService;
import vn.gotogether.moderation.service.SupportReportService;
import vn.gotogether.shared.security.AdminRole;
import vn.gotogether.shared.storage.FileStorage;
import vn.gotogether.stamps.service.BadgeService;

/**
 * Tiêu chí nghiệm thu phía máy chủ của ADM-15, cùng ADM-19 AT-03 và APP-39 AT-20 (hủy lượt). Chạy
 * qua API và database {@code gotogether_dev}, mỗi test rollback; kho file là bản giả.
 */
@SpringBootTest
@Transactional
class ModerationReviewAcceptanceIntegrationTest {

  private static final String REPLY = "Cảm ơn bạn, đội vận hành đã xử lý.";

  @Autowired WebApplicationContext context;
  @Autowired JdbcTemplate jdbc;
  @Autowired JwtService jwtService;
  @Autowired AdminLeaderboardService leaderboard;
  @Autowired BadgeService badges;
  @Autowired SupportReportService reports;
  @MockitoBean FileStorage storage;

  final int seed = ThreadLocalRandom.current().nextInt(100_000, 999_999);
  int sequence;
  MockMvc mvc;
  String lan;
  String hung;
  long lanId;
  long reporter;
  long city;
  long season;
  long week;
  long group;
  List<Long> members;

  @BeforeEach
  void setUp() {
    mvc = MockMvcBuilders.webAppContextSetup(context).apply(springSecurity()).build();
    lanId = admin("Lan");
    lan = token(lanId, AdminRole.MODERATOR);
    hung = token(admin("Hùng"), AdminRole.MODERATOR);
    reporter = user();
    city =
        id(
            "INSERT INTO city (code, name, short_name, created_at)"
                + " VALUES (?, 'ZT15', 'ZT', now()) RETURNING id",
            "Z" + seed);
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
    members = List.of(user(), user(), user(), user());
    group =
        id(
            "INSERT INTO player_group (city_id, name, invite_code, leader_user_id)"
                + " VALUES (?, 'ZT Gió Mùa', ?, ?) RETURNING id",
            city,
            "" + seed,
            members.getFirst());
    for (long m : members) {
      jdbc.update(
          "INSERT INTO group_member (group_id, city_id, user_id, role, joined_at)"
              + " VALUES (?, ?, ?, ?, now() - interval '1 day')",
          group,
          city,
          m,
          m == members.getFirst() ? "LEADER" : "MEMBER");
    }
  }

  // ---------- Hủy lượt, ẩn ảnh ----------

  @Test
  void AT_01_ADM15_huyLuotNhiemVuKho_truDiemGoTemBaoThanhVienVaGhiNhatKy() throws Exception {
    long hard = completion("HARD", 3);
    completion("EASY", 1);
    assertThat(points()).isEqualTo(4);
    long item = report("OTHER");
    link(item, hard)
        .andExpect(jsonPath("$.completion.groupName").value("ZT Gió Mùa"))
        .andExpect(jsonPath("$.completion.faceCount").value(3))
        .andExpect(jsonPath("$.completion.stampCount").value(4));

    decide(lan, item, "CANCEL_COMPLETION", "Chụp ảnh in", REPLY)
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.status").value("RESPONDED"))
        .andExpect(jsonPath("$.action").value("CANCEL_COMPLETION"))
        .andExpect(jsonPath("$.handledByName").value("Lan"));

    assertThat(points()).isEqualTo(1);
    assertThat(activeStamps(hard)).isZero();
    assertThat(
            jdbc.queryForMap(
                "SELECT status, cancelled_by, cancel_reason FROM mission_completion WHERE id = ?",
                hard))
        .containsEntry("status", "CANCELLED")
        .containsEntry("cancelled_by", String.valueOf(lanId))
        .containsEntry("cancel_reason", "Chụp ảnh in");
    assertThat(
            jdbc.queryForMap(
                "SELECT actor_id, reason FROM admin_audit_log"
                    + " WHERE action = 'REPORT_CANCEL_COMPLETION' AND target_id = ?",
                String.valueOf(hard)))
        .containsEntry("actor_id", String.valueOf(lanId))
        .containsEntry("reason", "Báo cáo #" + item + " – Chụp ảnh in");
    for (long m : members) {
      assertThat(notifications(m, "MSG-39-12")).hasSize(1);
    }
  }

  @Test
  void AT_20_APP39_adminHuyLuot_nguoiNhanTemNhanMsg39_12LuonGuiVaMoHoChieu() throws Exception {
    long hard = completion("HARD", 3);
    long member = members.getLast();
    jdbc.update(
        "INSERT INTO user_notification_setting (user_id, new_mission_enabled,"
            + " group_activity_enabled, proposal_badge_voucher_enabled, event_ticket_enabled) VALUES (?, false, false, false, false)",
        member);
    long item = report("OTHER");
    link(item, hard);

    decide(lan, item, "CANCEL_COMPLETION", null, null)
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.status").value("CLOSED"));

    Map<String, Object> n = notifications(member, "MSG-39-12").getFirst();
    assertThat(n)
        .containsEntry("category", "ALWAYS")
        .containsEntry("body", "Lượt hoàn thành “ZT HARD” đã bị hủy.")
        .containsEntry("route", "/cities/" + city + "/passport");
    // Người báo cáo không thuộc lượt, không có trả lời: không nhận gì
    assertThat(notifications(reporter, null)).isEmpty();
  }

  @Test
  void AT_03_ADM19_muaDaChot_khongHuyDuocLuot_bangTemGiuNguyen() throws Exception {
    long hard = completion("HARD", 3);
    jdbc.update("UPDATE season SET finalized_at = now() WHERE id = ?", season);
    long item = report("OTHER");
    link(item, hard).andExpect(jsonPath("$.completion.seasonFinalized").value(true));

    decide(lan, item, "CANCEL_COMPLETION", null, null)
        .andExpect(status().isConflict())
        .andExpect(jsonPath("$.code").value("MSG-A15-05"));

    assertThat(completionStatus(hard)).isEqualTo("VALID");
    assertThat(activeStamps(hard)).isEqualTo(4);
    // Ẩn ảnh vẫn được
    decide(lan, item, "HIDE_PHOTO", null, null).andExpect(status().isOk());
  }

  @Test
  void BR_06_ADM15_huyLuot_giuHuyHieuDaTrao_nhomLamLaiDuoc() throws Exception {
    long hard = completion("HARD", 3);
    long member = members.getFirst();
    badges.evaluate(member);
    int earned = badgeCount(member);
    assertThat(earned).isPositive();
    long item = report("OTHER");
    link(item, hard);
    decide(lan, item, "CANCEL_COMPLETION", null, null).andExpect(status().isOk());

    assertThat(badgeCount(member)).isEqualTo(earned);
    // Cùng nhóm, cùng lịch nhiệm vụ: ghi được lượt mới và tem mới
    Map<String, Object> old =
        jdbc.queryForMap(
            "SELECT mission_id, mission_schedule_id FROM mission_completion WHERE id = ?", hard);
    long again =
        complete((long) old.get("mission_id"), (long) old.get("mission_schedule_id"), "HARD", 3);
    assertThat(activeStamps(again)).isEqualTo(4);
    assertThat(points()).isEqualTo(3);
  }

  @Test
  void A2_ADM15_anAnh_giuTemVaDiem_khongAnHaiLan() throws Exception {
    long hard = completion("HARD", 3);
    long item = report("OTHER");
    link(item, hard);

    decide(lan, item, "HIDE_PHOTO", null, null)
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.completion.photoHidden").value(true));

    assertThat(activeStamps(hard)).isEqualTo(4);
    assertThat(points()).isEqualTo(3);
    long second = report("OTHER");
    // Lịch sử vi phạm của nhóm hiện ở báo cáo sau
    link(second, hard)
        .andExpect(jsonPath("$.history.length()").value(1))
        .andExpect(jsonPath("$.history[0].action").value("HIDE_PHOTO"));
    decide(lan, second, "HIDE_PHOTO", null, null).andExpect(status().isConflict());
    assertThat(itemStatus(second)).isEqualTo("IN_PROGRESS");
  }

  @Test
  void A3_ADM15_khoaTaiKhoanNguoiGuiAnh_canLyDo_vaDongBaoCao() throws Exception {
    long hard = completion("HARD", 3);
    long submitter = members.getFirst();
    long item = report("OTHER");
    decide(lan, item, "LOCK_ACCOUNT", "Gian lận ảnh nhiều lần", null)
        .andExpect(status().isConflict());
    link(item, hard).andExpect(jsonPath("$.completion.submittedById").value(submitter));

    decide(lan, item, "LOCK_ACCOUNT", "Ngắn", null)
        .andExpect(status().isBadRequest())
        .andExpect(jsonPath("$.code").value("MSG-A16-05"));
    decide(lan, item, "LOCK_ACCOUNT", "Gian lận ảnh nhiều lần", REPLY)
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.status").value("RESPONDED"))
        .andExpect(jsonPath("$.action").value("LOCK_ACCOUNT"))
        .andExpect(jsonPath("$.completion.submittedByStatus").value("LOCKED"));

    assertThat(
            jdbc.queryForObject(
                "SELECT reason FROM admin_audit_log WHERE action = 'USER_LOCK' AND target_id = ?",
                String.class,
                String.valueOf(submitter)))
        .isEqualTo("Báo cáo #" + item + " – Gian lận ảnh nhiều lần");
    // Tem, điểm giữ nguyên
    assertThat(points()).isEqualTo(3);
  }

  @Test
  void A5_ADM15_chuaGanLuot_khongAnAnhHoacHuyLuot() throws Exception {
    long item = report("OTHER");
    decide(lan, item, "HIDE_PHOTO", null, null).andExpect(status().isConflict());
    decide(lan, item, "CANCEL_COMPLETION", null, null).andExpect(status().isConflict());
  }

  @Test
  void A5_ADM15_timLuotTheoTenHoacMaNhom() throws Exception {
    long hard = completion("HARD", 3);
    for (String q : List.of("gió mùa", "gio mua", String.valueOf(seed))) {
      call(lan, get("/admin/moderation/completions").param("q", q))
          .andExpect(status().isOk())
          .andExpect(jsonPath("$[?(@.id == %d)]".formatted(hard)).exists());
    }
    // Ký tự % tìm đúng nghĩa đen
    call(lan, get("/admin/moderation/completions").param("q", "%"))
        .andExpect(jsonPath("$[?(@.id == %d)]".formatted(hard)).doesNotExist());
  }

  // ---------- Trả lời ----------

  @Test
  void AT_02_ADM15_traLoiBaoCao_nguoiGuiNhanMsg43_10VaThayDaPhanHoi() throws Exception {
    long item = report("MISSION_INFO");

    decide(lan, item, "DISMISS", null, REPLY).andExpect(status().isOk());

    assertThat(notifications(reporter, "MSG-43-10").getFirst())
        .containsEntry("category", "ALWAYS")
        .containsEntry("route", "/settings/support/reports?id=" + item);
    var mine = reports.mine(reporter).items().getFirst();
    assertThat(mine.status()).isEqualTo("RESPONDED");
    assertThat(mine.responseText()).isEqualTo(REPLY);
  }

  @Test
  void V_01_ADM15_traLoiSaiDoDai_traMsgA15_04VaKhongThucHienHanhDong() throws Exception {
    long hard = completion("HARD", 3);
    long item = report("OTHER");
    link(item, hard);
    for (String reply : List.of("Ngắn quá", "a".repeat(1001))) {
      decide(lan, item, "DISMISS", null, reply)
          .andExpect(status().isBadRequest())
          .andExpect(jsonPath("$.code").value("MSG-A15-04"));
    }
  }

  @Test
  void BR_01_ADM15_dongKhongTraLoi_mucDaDongKhongXuLyLai() throws Exception {
    long item = report("APP_BUG");
    decide(lan, item, "DISMISS", "Trùng báo cáo", null)
        .andExpect(jsonPath("$.status").value("CLOSED"))
        .andExpect(jsonPath("$.internalNote").value("Trùng báo cáo"));
    assertThat(notifications(reporter, null)).isEmpty();
    decide(lan, item, "DISMISS", null, REPLY).andExpect(status().isConflict());
  }

  // ---------- Yêu cầu gỡ ảnh ----------

  @Test
  void A6_ADM15_chuyenSangGoAnh_han7NgayLamViec_nguoiGuiVanThay_batBuocTraLoi() throws Exception {
    long item = report("OTHER");
    // Thứ Tư 23/12/2026 09:00 giờ VN; 7 ngày làm việc sau là Thứ Sáu 01/01/2027
    jdbc.update(
        "UPDATE moderation_item SET created_at = '2026-12-23T02:00:00Z' WHERE id = ?", item);

    call(lan, post("/admin/moderation/items/{id}/photo-removal", item))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.queue").value("PHOTO_REMOVAL"))
        .andExpect(jsonPath("$.dueAt").value("2027-01-01T02:00:00Z"));

    assertThat(reports.mine(reporter).items()).hasSize(1);
    decide(lan, item, "DISMISS", null, null)
        .andExpect(status().isBadRequest())
        .andExpect(jsonPath("$.code").value("MSG-A15-04"));
    decide(lan, item, "DISMISS", null, REPLY).andExpect(status().isOk());
    assertThat(notifications(reporter, "MSG-43-10")).hasSize(1);
  }

  @Test
  void A6_ADM15_suCoAnToan_khongChuyenDuoc() throws Exception {
    call(lan, post("/admin/moderation/items/{id}/photo-removal", report("SAFETY")))
        .andExpect(status().isConflict());
  }

  // ---------- Hàng chờ, giữ mục ----------

  @Test
  void BR_04_ADM15_suCoAnToanODau_roiToiHanGanNhat_danhDauQuaHan() throws Exception {
    // Hạn xa hơn mọi dữ liệu có sẵn trong database dùng chung
    jdbc.update("DELETE FROM moderation_action");
    jdbc.update("DELETE FROM moderation_attachment");
    jdbc.update("DELETE FROM moderation_item");
    long later = report("OTHER", "now() + interval '2 days'");
    long overdue = report("APP_BUG", "now() - interval '1 hour'");
    long safety = report("SAFETY", "now() + interval '20 hours'");
    long done = report("OTHER", "now() - interval '9 days'");
    jdbc.update("UPDATE moderation_item SET status = 'CLOSED' WHERE id = ?", done);

    call(lan, get("/admin/moderation/items"))
        .andExpect(jsonPath("$.totalItems").value(3))
        .andExpect(jsonPath("$.items[0].id").value(safety))
        .andExpect(jsonPath("$.items[1].id").value(overdue))
        .andExpect(jsonPath("$.items[1].overdue").value(true))
        .andExpect(jsonPath("$.items[2].id").value(later));
    call(lan, get("/admin/moderation/items").param("status", "ALL"))
        .andExpect(jsonPath("$.items[3].id").value(done))
        .andExpect(jsonPath("$.items[3].overdue").value(false));
    call(lan, get("/admin/moderation/pending-counts"))
        .andExpect(jsonPath("$.userReports").value(3))
        .andExpect(jsonPath("$.photoRemovals").value(0));
  }

  @Test
  void E1_ADM15_nguoiMoSauChiXem_traMsgA15_02_roiRaHoacQua2PhutThiXuLyDuoc() throws Exception {
    long item = report("OTHER");
    open(lan, item)
        .andExpect(jsonPath("$.status").value("IN_PROGRESS"))
        .andExpect(jsonPath("$.handlerName").doesNotExist());

    open(hung, item).andExpect(jsonPath("$.handlerName").value("Lan"));
    decide(hung, item, "DISMISS", null, REPLY)
        .andExpect(status().isConflict())
        .andExpect(jsonPath("$.code").value("MSG-A15-02"))
        .andExpect(jsonPath("$.params.Tên").value("Lan"));

    // Lan rời màn
    call(lan, delete("/admin/moderation/items/{id}/review", item))
        .andExpect(status().isNoContent());
    open(hung, item).andExpect(jsonPath("$.handlerName").doesNotExist());
    open(lan, item).andExpect(jsonPath("$.handlerName").value("Hùng"));

    // Hùng tắt máy: quá 2 phút không báo còn mở
    jdbc.update(
        "UPDATE moderation_item SET handling_since = now() - interval '121 seconds' WHERE id = ?",
        item);
    decide(lan, item, "DISMISS", null, REPLY).andExpect(status().isOk());
  }

  @Test
  void STT_4_ADM15_luuGhiChuNoiBo_toiDa500KyTu() throws Exception {
    long item = report("OTHER");
    note(item, "a".repeat(500)).andExpect(status().isOk());
    note(item, "a".repeat(501)).andExpect(status().isBadRequest());
    note(item, " Đã gọi quản lý ").andExpect(jsonPath("$.internalNote").value("Đã gọi quản lý"));
    assertThat(itemStatus(item)).isEqualTo("NEW");
  }

  @Test
  void NFR_06_ADM15_anhChiXemDuocKhiCoQuyen_vaDungMuc() throws Exception {
    byte[] bytes = {1, 2, 3};
    when(storage.read("completion-photos/zt.jpg")).thenAnswer(i -> new ByteArrayInputStream(bytes));
    when(storage.read("support-reports/zt.png")).thenAnswer(i -> new ByteArrayInputStream(bytes));
    long item = report("OTHER");
    long other = report("OTHER");
    link(item, completion("HARD", 3));
    long attachment =
        id(
            "INSERT INTO moderation_attachment (item_id, file_url)"
                + " VALUES (?, 'support-reports/zt.png') RETURNING id",
            item);

    call(lan, get("/admin/moderation/items/{id}/completion-photo", item))
        .andExpect(status().isOk())
        .andExpect(content().contentType("image/jpeg"))
        .andExpect(content().bytes(bytes));
    call(lan, get("/admin/moderation/items/{id}/attachments/{a}", item, attachment))
        .andExpect(content().contentType("image/png"));
    call(lan, get("/admin/moderation/items/{id}/attachments/{a}", other, attachment))
        .andExpect(status().isNotFound());

    String contentRole = token(admin("Nội dung"), AdminRole.CONTENT);
    call(contentRole, get("/admin/moderation/items/{id}/completion-photo", item))
        .andExpect(status().isForbidden());
    call(contentRole, get("/admin/moderation/items")).andExpect(status().isForbidden());
  }

  // ---------- Dữ liệu mẫu ----------

  private long id(String sql, Object... args) {
    return jdbc.queryForObject(sql, Long.class, args);
  }

  private long user() {
    return id(
        "INSERT INTO app_user (username, display_name, status) VALUES (?, 'ZT', 'ACTIVE')"
            + " RETURNING id",
        "zt15_" + seed + "_" + sequence++);
  }

  private long admin(String name) {
    return id(
        "INSERT INTO admin_account (email, full_name, role, status, password_hash)"
            + " VALUES (?, ?, 'MODERATOR', 'ACTIVE', 'x') RETURNING id",
        "zt15-" + seed + "-" + sequence++ + "@test.invalid",
        name);
  }

  private String token(long admin, AdminRole role) {
    jdbc.update("UPDATE admin_account SET role = ? WHERE id = ?", role.name(), admin);
    Instant expires = Instant.now().plusSeconds(3600);
    long session =
        id(
            "INSERT INTO admin_session (admin_id, token_hash, last_activity_at, expires_at)"
                + " VALUES (?, gen_random_uuid()::text, now(), ?) RETURNING id",
            admin,
            Timestamp.from(expires));
    return jwtService.issueAdminToken(admin, session, role, null, expires).value();
  }

  private long report(String category) {
    return report(category, "now() + interval '3 days'");
  }

  private long report(String category, String dueAt) {
    return id(
        "INSERT INTO moderation_item (queue, reporter_user_id, category, description, due_at)"
            + " VALUES ('USER_REPORT', ?, ?, 'Nhóm này chụp ảnh in, không đi thật.', "
            + dueAt
            + ") RETURNING id",
        reporter,
        category);
  }

  /** Nhiệm vụ mới của tuần này, đã được nhóm hoàn thành, đủ tem cho 4 thành viên. */
  private long completion(String difficulty, int points) {
    long mission =
        id(
            "INSERT INTO mission (code, city_id, title, description, mission_type, difficulty,"
                + " status) VALUES (?, ?, ?, 'x', 'CITY_FREE', ?, 'READY') RETURNING id",
            "ZT-" + seed + "-" + sequence++,
            city,
            "ZT " + difficulty,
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
    return complete(mission, schedule, difficulty, points);
  }

  private long complete(long mission, long schedule, String difficulty, int points) {
    long attempt =
        id(
            "INSERT INTO mission_attempt (mission_schedule_id, mission_id, group_id, user_id,"
                + " submit_deadline_at, status) VALUES (?, ?, ?, ?, now(), 'COMPLETED')"
                + " RETURNING id",
            schedule,
            mission,
            group,
            members.getFirst());
    long completion =
        id(
            "INSERT INTO mission_completion (attempt_id, mission_schedule_id, mission_id,"
                + " season_id, season_week_id, city_id, group_id, submitted_by, completed_at,"
                + " difficulty, points, back_photo_url, face_count)"
                + " VALUES (?, ?, ?, ?, ?, ?, ?, ?, now(), ?, ?, 'completion-photos/zt.jpg', 3)"
                + " RETURNING id",
            attempt,
            schedule,
            mission,
            season,
            week,
            city,
            group,
            members.getFirst(),
            difficulty,
            points);
    for (long m : members) {
      jdbc.update(
          "INSERT INTO completion_participant (completion_id, user_id) VALUES (?, ?)",
          completion,
          m);
      jdbc.update(
          "INSERT INTO stamp (user_id, mission_id, completion_id, city_id, season_id,"
              + " season_week_id, group_name_snapshot, awarded_at)"
              + " VALUES (?, ?, ?, ?, ?, ?, 'ZT Gió Mùa', now())",
          m,
          mission,
          completion,
          city,
          season,
          week);
    }
    return completion;
  }

  /** Điểm mùa của nhóm trên bảng xếp hạng; 0 khi nhóm không còn trên bảng. */
  private int points() {
    return leaderboard.leaderboard(city, season, 1, 10).items().stream()
        .filter(e -> e.groupId() == group)
        .mapToInt(e -> e.points())
        .findFirst()
        .orElse(0);
  }

  private int activeStamps(long completion) {
    return jdbc.queryForObject(
        "SELECT count(*) FROM stamp WHERE completion_id = ? AND status = 'ACTIVE'",
        Integer.class,
        completion);
  }

  private int badgeCount(long user) {
    return jdbc.queryForObject(
        "SELECT count(*) FROM user_badge WHERE user_id = ?", Integer.class, user);
  }

  private String completionStatus(long completion) {
    return jdbc.queryForObject(
        "SELECT status FROM mission_completion WHERE id = ?", String.class, completion);
  }

  private String itemStatus(long item) {
    return jdbc.queryForObject(
        "SELECT status FROM moderation_item WHERE id = ?", String.class, item);
  }

  private List<Map<String, Object>> notifications(long user, String type) {
    return jdbc.queryForList(
        "SELECT category, body, target_params ->> 'route' AS route FROM notification"
            + " WHERE user_id = ? AND notif_type = coalesce(?, notif_type)",
        user,
        type);
  }

  private ResultActions call(String token, MockHttpServletRequestBuilder request) throws Exception {
    return mvc.perform(request.header("Authorization", "Bearer " + token));
  }

  private ResultActions open(String token, long item) throws Exception {
    return call(token, post("/admin/moderation/items/{id}/review", item))
        .andExpect(status().isOk());
  }

  private ResultActions link(long item, long completion) throws Exception {
    open(lan, item);
    return call(
            lan,
            put("/admin/moderation/items/{id}/completion", item)
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"completionId\":%d}".formatted(completion)))
        .andExpect(status().isOk());
  }

  private ResultActions note(long item, String note) throws Exception {
    return call(
        lan,
        put("/admin/moderation/items/{id}/note", item)
            .contentType(MediaType.APPLICATION_JSON)
            .content("{\"note\":\"%s\"}".formatted(note)));
  }

  private ResultActions decide(String token, long item, String action, String note, String reply)
      throws Exception {
    return call(
        token,
        post("/admin/moderation/items/{id}/decision", item)
            .contentType(MediaType.APPLICATION_JSON)
            .content(
                "{\"action\":\"%s\",\"note\":%s,\"reply\":%s}"
                    .formatted(action, json(note), json(reply))));
  }

  private static String json(String text) {
    return text == null ? "null" : "\"" + text + "\"";
  }
}
