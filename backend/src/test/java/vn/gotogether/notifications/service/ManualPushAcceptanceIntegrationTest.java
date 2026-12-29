package vn.gotogether.notifications.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.anyList;
import static org.mockito.Mockito.doReturn;
import static org.mockito.Mockito.doThrow;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;
import static org.springframework.security.test.web.servlet.setup.SecurityMockMvcConfigurers.springSecurity;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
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
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.context.WebApplicationContext;
import vn.gotogether.auth.service.JwtService;
import vn.gotogether.notifications.dto.response.AppNotificationList.AppNotification;
import vn.gotogether.notifications.service.push.PushSender;
import vn.gotogether.notifications.service.push.PushSender.PushMessage;
import vn.gotogether.notifications.service.push.PushSender.PushResult;
import vn.gotogether.shared.security.AdminRole;

/** Thông báo đẩy thủ công (ADM-21), cùng phần app thấy ở APP-39. */
@SpringBootTest
@Transactional
class ManualPushAcceptanceIntegrationTest {

  private static final String BASE = "/admin/notifications";

  @Autowired WebApplicationContext context;
  @Autowired JdbcTemplate jdbc;
  @Autowired JwtService jwtService;
  @Autowired AppNotificationService inbox;
  @Autowired ManualPushDispatcher dispatcher;
  @MockitoBean QuietHours quietHours;
  @MockitoBean PushSender sender;

  final int seed = ThreadLocalRandom.current().nextInt(100_000, 999_999);
  final List<PushMessage> pushed = new ArrayList<>();
  int sequence;
  MockMvc mvc;
  String content;
  long city;

  @BeforeEach
  void setUp() {
    mvc = MockMvcBuilders.webAppContextSetup(context).apply(springSecurity()).build();
    content = token(AdminRole.CONTENT);
    city = city();
    when(sender.sendAll(anyList()))
        .thenAnswer(
            call -> {
              List<PushMessage> messages = call.getArgument(0);
              pushed.addAll(messages);
              return messages.stream()
                  .map(m -> new PushResult(m.tokens().size(), List.of()))
                  .toList();
            });
  }

  @Test
  void AT_01_ADM21_nguoiTatCongTac_khongNhanDay_nhungThayTrongApp39() throws Exception {
    long a = user(city);
    device(a);
    long b = user(city);
    device(b);
    jdbc.update(
        "INSERT INTO user_notification_setting (user_id, group_activity_enabled) VALUES (?, FALSE)",
        a);

    String body = body("CITY", city, "GROUP_ACTIVITY", "Tuần này đi đâu?", "Rủ nhóm đi ngay!");
    preview(body)
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.recipientCount").value(2))
        .andExpect(jsonPath("$.pushCount").value(1))
        .andExpect(jsonPath("$.limitedCount").value(0));
    send(body).andExpect(status().isNoContent());
    long campaign = campaign();
    dispatcher.dispatch(campaign, "/groups");

    for (long user : List.of(a, b)) {
      AppNotification n = inbox.list(user, null).items().getFirst();
      assertThat(n.title()).isEqualTo("Tuần này đi đâu?");
      assertThat(n.body()).isEqualTo("Rủ nhóm đi ngay!");
      assertThat(n.route()).isEqualTo("/groups");
      assertThat(n.read()).isFalse();
    }
    assertThat(pushed).hasSize(1);
    PushMessage message = pushed.getFirst();
    assertThat(message.tokens()).containsExactly("zt-" + seed + "-" + b);
    assertThat(message.title()).isEqualTo("Tuần này đi đâu?");
    assertThat(message.data())
        .containsEntry("route", "/groups")
        .containsEntry("id", String.valueOf(inbox.list(b, null).items().getFirst().id()));
    history(campaign, "SENT", 2, 1, 0);
  }

  @Test
  void AT_02_ADM21_trongKhung22hToi7h_MSG_A21_03_khongGui() throws Exception {
    long a = user(city);
    when(quietHours.active()).thenReturn(true);
    String body = body("CITY", city, "NEW_MISSION", "Tuần mới", "Đi thôi");

    preview(body)
        .andExpect(status().isConflict())
        .andExpect(jsonPath("$.code").value("MSG-A21-03"));
    send(body).andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("MSG-A21-03"));

    assertThat(inbox.list(a, null).items()).isEmpty();
    verifyNoInteractions(sender);
  }

  @Test
  void V_01_ADM21_tieuDeNoiDungSaiDoDai_MSG_A21_02() throws Exception {
    user(city);
    for (String[] text :
        List.of(
            new String[] {" ", "Nội dung"},
            new String[] {"Tiêu đề", ""},
            new String[] {"a".repeat(51), "Nội dung"},
            new String[] {"Tiêu đề", "a".repeat(151)})) {
      send(body("CITY", city, "NEW_MISSION", text[0], text[1]))
          .andExpect(status().isBadRequest())
          .andExpect(jsonPath("$.code").value("MSG-A21-02"));
    }
    preview(body("CITY", city, "NEW_MISSION", "a".repeat(50), "a".repeat(150)))
        .andExpect(status().isOk());
  }

  @Test
  void AT_03_ADM21_du2LanDayTrong7Ngay_thiChiThayTrongApp() throws Exception {
    long a = user(city);
    device(a);
    for (int i = 1; i <= 2; i++) {
      sendAndDispatch("Lần " + i);
    }
    long b = user(city);
    device(b);
    pushed.clear();
    preview(body("CITY", city, "NEW_MISSION", "Lần 3", "Đi thôi"))
        .andExpect(jsonPath("$.recipientCount").value(2))
        .andExpect(jsonPath("$.pushCount").value(1))
        .andExpect(jsonPath("$.limitedCount").value(1));
    sendAndDispatch("Lần 3");
    assertThat(titles(a)).containsExactly("Lần 3", "Lần 2", "Lần 1");
    assertThat(titles(b)).containsExactly("Lần 3");
    assertThat(pushed).hasSize(1);
    assertThat(pushed.getFirst().tokens()).containsExactly("zt-" + seed + "-" + b);

    // Quá 7 ngày thì nhận đẩy lại; "Lần 3" chỉ có trong app nên không tính lượt
    jdbc.update(
        "UPDATE notification SET pushed_at = pushed_at - interval '8 days' WHERE user_id = ?", a);
    pushed.clear();
    sendAndDispatch("Lần 4");
    assertThat(pushed).hasSize(2);
  }

  @Test
  void BR_03_ADM21_thongBaoChiCoTrongApp_khongTinhLuot() throws Exception {
    long a = user(city);
    for (int i = 1; i <= 3; i++) {
      sendAndDispatch("Lần " + i);
    }
    device(a);
    preview(body("CITY", city, "NEW_MISSION", "Lần 4", "Đi thôi"))
        .andExpect(jsonPath("$.pushCount").value(1))
        .andExpect(jsonPath("$.limitedCount").value(0));
    sendAndDispatch("Lần 4");
    assertThat(pushed).hasSize(1);
  }

  @Test
  void BR_04_BR_05_ADM21_khongGuiLoaiLuonGui_vaLoaiVe() throws Exception {
    for (String category : List.of("ALWAYS", "EVENT_TICKET")) {
      send(body("CITY", city, category, "Tiêu đề", "Nội dung")).andExpect(status().isBadRequest());
    }
  }

  @Test
  void AC_01_ADM21_guiLaiCungMa_khongGuiThem_vaGhiNhatKy() throws Exception {
    long a = user(city);
    String body = body("CITY", city, "NEW_MISSION", "Tuần mới", "Đi thôi");
    send(body).andExpect(status().isNoContent());
    send(body).andExpect(status().isNoContent());
    assertThat(inbox.list(a, null).items()).hasSize(1);
    assertThat(
            jdbc.queryForList(
                "SELECT action || ' ' || reason FROM admin_audit_log"
                    + " WHERE target_type = 'NOTIFICATION_CAMPAIGN' AND target_id = ?",
                String.class,
                String.valueOf(campaign())))
        .containsExactly("NOTIFICATION_SEND 1 người nhận");
  }

  @Test
  void luongChinh2_ADM21_doiTuong_thanhPho_coNhom_chuaCoNhom() throws Exception {
    long other = city();
    long resident = user(city);
    long visitor = user(other);
    join(visitor, city);
    long outsider = user(other);
    long locked = user(city);
    jdbc.update("UPDATE app_user SET status = 'LOCKED' WHERE id = ?", locked);

    // Sống ở thành phố đó, hoặc có nhóm ở đó
    send(body("CITY", city, "NEW_MISSION", "Thành phố", "Đi thôi"))
        .andExpect(status().isNoContent());
    assertThat(titles(resident)).containsExactly("Thành phố");
    assertThat(titles(visitor)).containsExactly("Thành phố");
    assertThat(titles(outsider)).isEmpty();
    assertThat(titles(locked)).isEmpty();

    send(body("GROUP_MEMBERS", null, "NEW_MISSION", "Có nhóm", "Đi thôi"))
        .andExpect(status().isNoContent());
    assertThat(titles(visitor)).containsExactly("Có nhóm", "Thành phố");
    assertThat(titles(resident)).containsExactly("Thành phố");

    send(body("NO_GROUP", null, "NEW_MISSION", "Chưa có nhóm", "Đi thôi"))
        .andExpect(status().isNoContent());
    assertThat(titles(outsider)).containsExactly("Chưa có nhóm");
    assertThat(titles(visitor)).doesNotContain("Chưa có nhóm");

    send(body("CITY", null, "NEW_MISSION", "Thiếu", "Đi thôi")).andExpect(status().isNotFound());
  }

  @Test
  void AT_04_ADM21_soNguoiMo_tinhMotLan_khongTinhDocHet() throws Exception {
    long a = user(city);
    long b = user(city);
    send(body("CITY", city, "NEW_MISSION", "Tuần mới", "Đi thôi"))
        .andExpect(status().isNoContent());
    long campaign = campaign();
    dispatcher.dispatch(campaign, "/home");

    inbox.markAllRead(a);
    inbox.markAllRead(b);
    history(campaign, "SENT", 2, 0, 0);

    long id = inbox.list(a, null).items().getFirst().id();
    inbox.markRead(b, id); // không phải thông báo của b
    inbox.markRead(a, id);
    inbox.markRead(a, id);
    history(campaign, "SENT", 2, 0, 1);
  }

  @Test
  void guiDayLoi_ADM21_trangThaiGianDoan_vaMaMayHongBiXoa() throws Exception {
    long a = user(city);
    device(a);
    send(body("CITY", city, "NEW_MISSION", "Tuần mới", "Đi thôi"))
        .andExpect(status().isNoContent());
    long campaign = campaign();
    doThrow(new IllegalStateException("mất kết nối")).when(sender).sendAll(anyList());
    dispatcher.dispatch(campaign, "/home");
    history(campaign, "FAILED", 1, 0, 0);

    doReturn(List.of(new PushResult(0, List.of("zt-" + seed + "-" + a))))
        .when(sender)
        .sendAll(anyList());
    dispatcher.dispatch(campaign, "/home");
    history(campaign, "SENT", 1, 0, 0);
    assertThat(id("SELECT count(*) FROM user_device WHERE user_id = ? AND push_token IS NULL", a))
        .isEqualTo(1);
  }

  @Test
  void quyen_ADM21_quanTriVaNoiDung() throws Exception {
    mvc.perform(get(BASE).header("Authorization", token(AdminRole.ADMIN)))
        .andExpect(status().isOk());
    mvc.perform(get(BASE).header("Authorization", token(AdminRole.MODERATOR)))
        .andExpect(status().isForbidden());
    mvc.perform(get(BASE)).andExpect(status().isUnauthorized());
  }

  private void history(long campaign, String status, int recipients, int pushes, int opened)
      throws Exception {
    mvc.perform(get(BASE).header("Authorization", content))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.items[0].id").value(campaign))
        .andExpect(jsonPath("$.items[0].senderName").value("Lan"))
        .andExpect(
            jsonPath("$.items[0].cityName")
                .value(
                    jdbc.queryForObject("SELECT name FROM city WHERE id = ?", String.class, city)))
        .andExpect(jsonPath("$.items[0].status").value(status))
        .andExpect(jsonPath("$.items[0].recipientCount").value(recipients))
        .andExpect(jsonPath("$.items[0].pushedCount").value(pushes))
        .andExpect(jsonPath("$.items[0].openedCount").value(opened));
  }

  private static String body(
      String audience, Long city, String category, String title, String body) {
    return """
        {"clientRequestId": "%s", "audience": "%s", "cityId": %s, "category": "%s",
         "title": "%s", "body": "%s", "target": "GROUPS"}
        """
        .formatted(UUID.randomUUID(), audience, city, category, title, body);
  }

  private ResultActions preview(String body) throws Exception {
    return postJson(BASE + "/preview", body);
  }

  private ResultActions send(String body) throws Exception {
    return postJson(BASE, body);
  }

  private void sendAndDispatch(String title) throws Exception {
    send(body("CITY", city, "NEW_MISSION", title, "Đi thôi")).andExpect(status().isNoContent());
    dispatcher.dispatch(campaign(), "/home");
  }

  private ResultActions postJson(String path, String body) throws Exception {
    return mvc.perform(
        post(path)
            .header("Authorization", content)
            .contentType(MediaType.APPLICATION_JSON)
            .content(body));
  }

  private List<String> titles(long user) {
    return inbox.list(user, null).items().stream().map(AppNotification::title).toList();
  }

  private long campaign() {
    return id("SELECT max(id) FROM notification_campaign");
  }

  private long user(long mainCity) {
    return id(
        "INSERT INTO app_user (username, display_name, status, main_city_id, profile_completed_at)"
            + " VALUES (?, 'ZT21', 'ACTIVE', ?, now()) RETURNING id",
        "zt21." + seed + "." + sequence++,
        mainCity);
  }

  private void device(long user) {
    jdbc.update(
        "INSERT INTO user_device (user_id, device_id, platform, push_token)"
            + " VALUES (?, 'd', 'IOS', ?)",
        user,
        "zt-" + seed + "-" + user);
  }

  private void join(long user, long groupCity) {
    long group =
        id(
            "INSERT INTO player_group (city_id, name, invite_code, leader_user_id)"
                + " VALUES (?, 'ZT21', ?, ?) RETURNING id",
            groupCity,
            String.valueOf(seed),
            user);
    jdbc.update(
        "INSERT INTO group_member (group_id, user_id, city_id, role) VALUES (?, ?, ?, 'LEADER')",
        group,
        user,
        groupCity);
  }

  private long city() {
    return id(
        "INSERT INTO city (code, name, short_name, created_at)"
            + " VALUES (?, ?, 'ZT', now()) RETURNING id",
        "Y" + sequence + seed,
        "ZT21 " + seed + " " + sequence++);
  }

  private String token(AdminRole role) {
    long account =
        id(
            "INSERT INTO admin_account (email, full_name, role, status, password_hash)"
                + " VALUES (?, 'Lan', ?, 'ACTIVE', 'x') RETURNING id",
            "zt21-" + seed + "-" + sequence++ + "@test.invalid",
            role.name());
    Instant expires = Instant.now().plusSeconds(3600);
    long session =
        id(
            "INSERT INTO admin_session (admin_id, token_hash, last_activity_at, expires_at)"
                + " VALUES (?, gen_random_uuid()::text, now(), ?) RETURNING id",
            account,
            Timestamp.from(expires));
    return "Bearer " + jwtService.issueAdminToken(account, session, role, null, expires).value();
  }

  private long id(String sql, Object... args) {
    return jdbc.queryForObject(sql, Long.class, args);
  }
}
