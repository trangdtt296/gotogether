package vn.gotogether.groups;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.assertj.core.api.Assertions.catchThrowableOfType;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.when;

import java.util.List;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.system.CapturedOutput;
import org.springframework.boot.test.system.OutputCaptureExtension;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.groups.dto.request.CreateGroupRequest;
import vn.gotogether.groups.dto.request.JoinGroupRequest;
import vn.gotogether.groups.dto.response.LeadershipHandoverResponse;
import vn.gotogether.groups.service.CreateGroupService;
import vn.gotogether.groups.service.GroupDetailService;
import vn.gotogether.groups.service.GroupManageService;
import vn.gotogether.groups.service.JoinGroupService;
import vn.gotogether.groups.service.LeadershipHandoverService;
import vn.gotogether.groups.service.MyGroupService;
import vn.gotogether.settings.api.BannedWordApi;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.shared.error.ApiException;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.MsgCode;

/** AT phía máy chủ của APP-11, 12, 15, 16, 39 trên database thật. Rollback sau test. */
@SpringBootTest
@Transactional
@ExtendWith(OutputCaptureExtension.class)
class GroupAcceptanceIntegrationTest {

  @Autowired CreateGroupService create;
  @Autowired MyGroupService myGroups;
  @Autowired GroupDetailService detail;
  @Autowired GroupManageService manage;
  @Autowired LeadershipHandoverService handovers;
  @Autowired JoinGroupService joining;
  @Autowired SystemParameterApi parameters;
  @Autowired JdbcTemplate jdbc;
  @MockitoBean BannedWordApi bannedWords;

  long hanoi;
  long saigon;
  long leader;
  long second;
  long third;

  @BeforeEach
  void setUp() {
    hanoi = city("ZT-G1");
    saigon = city("ZT-G2");
    leader = user("zt_lead", "ZT Trưởng");
    second = user("zt_two", "ZT Hai");
    third = user("zt_three", "ZT Ba");
  }

  @Test
  void AT_01_APP11_groupWithLatestMemberJoinIsListedFirst() {
    long a = group(leader, "ZT A", hanoi);
    long b = group(leader, "ZT B", saigon);
    member(a, second, hanoi, "now() + interval '1 hour'");
    member(b, third, saigon, "now() + interval '2 hours'");

    assertThat(myGroups.list(leader).groups()).extracting(g -> g.id()).containsExactly(b, a);
  }

  @Test
  void AT_03_APP11_groupWithoutSeasonPointsHasNoRank() {
    group(leader, "ZT A", hanoi);

    assertThat(myGroups.list(leader).groups()).singleElement().extracting(g -> g.rank()).isNull();
  }

  @Test
  void AT_01_APP12_cityWithAGroupIsNotOffered() {
    group(leader, "ZT A", hanoi);

    assertThat(create.options(leader).freeCities())
        .extracting(c -> c.id())
        .contains(saigon)
        .doesNotContain(hanoi);
  }

  @Test
  void AT_03_APP12_bannedNameIsRejectedWithMsg1203() {
    when(bannedWords.containsBannedWord(anyString())).thenReturn(true);

    assertThat(rejected(() -> group(leader, "ZT cấm", hanoi))).isEqualTo(MsgCode.MSG_12_03);
    assertThat(create.options(leader).freeCities()).extracting(c -> c.id()).contains(hanoi);
  }

  @Test
  void AT_04_APP12_creatorIsLeaderAndCodeHasNoConfusingCharacters() {
    var created = create.create(leader, new CreateGroupRequest("ZT A", hanoi, null, null));

    assertThat(created.inviteCode()).matches("[A-HJ-NP-Z2-9]{6}");
    assertThat(detail.detail(leader, created.id()).leader()).isTrue();
  }

  @Test
  void AT_01_APP15_leaderFirstThenJoinOrder() {
    long g = group(leader, "ZT A", hanoi);
    member(g, third, hanoi, "now() + interval '1 hour'");
    member(g, second, hanoi, "now() + interval '2 hours'");

    var members = detail.detail(third, g).members();

    assertThat(members).extracting(m -> m.name()).containsExactly("ZT Trưởng", "ZT Ba", "ZT Hai");
    assertThat(members).extracting(m -> m.leader()).containsExactly(true, false, false);
    assertThat(members).extracting(m -> m.me()).containsExactly(false, true, false);
  }

  @Test
  void AT_02_APP16_memberCannotUseLeaderActions() {
    long g = group(leader, "ZT A", hanoi);
    member(g, second, hanoi, "now()");

    assertThat(rejected(() -> manage.rename(second, g, "Đổi tên"))).isEqualTo(MsgCode.MSG_16_10);
    assertThat(rejected(() -> manage.dissolve(second, g))).isEqualTo(MsgCode.MSG_16_10);
    assertThat(rejected(() -> manage.removeMember(second, g, leader))).isEqualTo(MsgCode.MSG_16_10);
    assertThat(detail.detail(leader, g).name()).isEqualTo("ZT A");
  }

  @Test
  void AT_03_APP16_approvingIntoFullGroupKeepsRequestPending() {
    long g = group(leader, "ZT A", hanoi);
    int max = parameters.getInt(ParamKey.GROUP_MAX_MEMBERS);
    for (int i = 1; i < max; i++) {
      member(g, user("zt_full" + i, "ZT " + i), hanoi, "now()");
    }
    long request = request(g, third, hanoi);

    assertThat(rejected(() -> manage.approve(leader, g, request))).isEqualTo(MsgCode.MSG_16_11);
    assertThat(status(request)).isEqualTo("PENDING");
  }

  @Test
  void APP14_groupJoinEventIsRecordedWithMemberCountWhenApproved(CapturedOutput output) {
    long g = group(leader, "ZT A", hanoi);
    long request = request(g, second, hanoi);

    manage.approve(leader, g, request);

    assertThat(status(request)).isEqualTo("APPROVED");
    assertThat(output).contains("event=group_join memberCount=2");
  }

  @Test
  void AT_04_APP16_rejectingRemovesRequestAndNotifiesSender() {
    long g = group(leader, "ZT A", hanoi);
    long request = request(g, second, hanoi);

    manage.reject(leader, g, request);

    assertThat(manage.view(leader, g).requests()).isEmpty();
    assertThat(
            jdbc.queryForList(
                "SELECT notif_type FROM notification WHERE user_id = ?", String.class, second))
        .containsExactly("MSG-14-10");
  }

  @Test
  void AT_10_APP39_approverLeaverAndDissolverGetNoNotificationAboutOwnAction() {
    long g = group(leader, "ZT A", hanoi);
    member(g, second, hanoi, "now()");

    // Người duyệt: người mới và thành viên khác nhận, trưởng nhóm vừa duyệt thì không
    manage.approve(leader, g, request(g, third, hanoi));
    assertThat(notifications(third)).containsExactly("MSG-39-06");
    assertThat(notifications(second)).containsExactly("MSG-39-07");
    assertThat(notifications(leader)).isEmpty();

    // Người rời nhóm: những người còn lại nhận
    manage.leave(third, g, null);
    assertThat(notifications(third)).containsExactly("MSG-39-06");
    assertThat(notifications(second)).containsExactly("MSG-39-07", "MSG-39-08");
    assertThat(notifications(leader)).containsExactly("MSG-39-08");

    // Trưởng nhóm giải tán: thành viên nhận, trưởng nhóm không
    manage.dissolve(leader, g);
    assertThat(notifications(second)).containsExactly("MSG-39-07", "MSG-39-08", "MSG-39-10");
    assertThat(notifications(leader)).containsExactly("MSG-39-08");
  }

  @Test
  void AT_06_APP16_successorBecomesLeaderAndSeesPendingRequests() {
    long g = group(leader, "ZT A", hanoi);
    member(g, second, hanoi, "now()");
    request(g, third, hanoi);

    manage.leave(leader, g, second);

    var view = manage.view(second, g);
    assertThat(view.leader()).isTrue();
    assertThat(view.requests()).hasSize(1);
    assertThat(myGroups.list(leader).groups()).isEmpty();
  }

  @Test
  void AT_07_APP16_lastMemberLeavingDissolvesGroup() {
    long g = group(leader, "ZT A", hanoi);

    manage.leave(leader, g, null);

    assertThat(jdbc.queryForObject("SELECT status FROM player_group WHERE id = ?", String.class, g))
        .isEqualTo("DISSOLVED");
  }

  @Test
  void AT_18_APP42_handoverPreviewNamesEarliestMemberOrNobody() {
    long a = group(leader, "ZT A", hanoi);
    group(leader, "ZT B", saigon);
    member(a, third, hanoi, "now() + interval '2 hours'");
    member(a, second, hanoi, "now() + interval '1 hour'");

    assertThat(handovers.preview(leader))
        .containsExactlyInAnyOrder(
            new LeadershipHandoverResponse("ZT A", "ZT Hai"),
            new LeadershipHandoverResponse("ZT B", null));
    assertThat(handovers.preview(second)).isEmpty();
  }

  @Test
  void AT_02_APP14_leaderHandsOverOldGroupWhenJoiningAnother() {
    long old = group(leader, "ZT A", hanoi);
    member(old, second, hanoi, "now()");
    request(old, user("zt_four", "ZT Bốn"), hanoi);
    var target = create.create(third, new CreateGroupRequest("ZT B", hanoi, null, null));

    joining.request(leader, new JoinGroupRequest(target.inviteCode(), "zt-device", old, second));

    var view = manage.view(second, old);
    assertThat(view.leader()).isTrue();
    assertThat(view.requests()).hasSize(1);
    assertThat(view.members()).hasSize(1);
    assertThat(manage.view(third, target.id()).requests()).hasSize(1);
  }

  @Test
  void AT_03_APP14_leaderWithoutValidSuccessorKeepsOldGroup() {
    long old = group(leader, "ZT A", hanoi);
    member(old, second, hanoi, "now()");
    var target = create.create(third, new CreateGroupRequest("ZT B", hanoi, null, null));
    String code = target.inviteCode();

    assertThatThrownBy(
            () -> joining.request(leader, new JoinGroupRequest(code, "zt-device", old, null)))
        .isInstanceOf(ApiException.class)
        .hasMessageContaining("chọn trưởng nhóm mới");
    // Người được chọn không còn trong nhóm cũ
    assertThat(
            rejected(
                () -> joining.request(leader, new JoinGroupRequest(code, "zt-device", old, third))))
        .isEqualTo(MsgCode.MSG_16_08);

    assertThat(manage.view(leader, old).leader()).isTrue();
    assertThat(manage.view(third, target.id()).requests()).isEmpty();
  }

  @Test
  void APP14_BR07_BR06_messagesUseLimitsFromParameters() {
    var created = create.create(leader, new CreateGroupRequest("ZT A", hanoi, null, null));
    int max = parameters.getInt(ParamKey.GROUP_MAX_MEMBERS);
    for (int i = 1; i < max; i++) {
      member(created.id(), user("zt_full" + i, "ZT " + i), hanoi, "now()");
    }
    var full =
        catchThrowableOfType(
            BusinessException.class,
            () ->
                joining.preview(
                    second, new JoinGroupRequest(created.inviteCode(), "zt-device", null, null)));
    assertThat(full.getMsgCode()).isEqualTo(MsgCode.MSG_14_11);
    assertThat(full.getParams()).containsEntry("số thành viên tối đa", max);

    BusinessException last = null;
    for (int i = 0; i <= parameters.getInt(ParamKey.GROUP_CODE_MAX_ATTEMPTS); i++) {
      last =
          catchThrowableOfType(
              BusinessException.class,
              () ->
                  joining.preview(
                      third, new JoinGroupRequest("ZZZZZZ", "zt-device-3", null, null)));
    }
    assertThat(last.getMsgCode()).isEqualTo(MsgCode.MSG_14_06);
    assertThat(last.getParams())
        .containsEntry("số phút", (long) parameters.getInt(ParamKey.GROUP_CODE_LOCK_MINUTES));
  }

  @Test
  void AT_09_APP16_stampsStayAfterRemovalAndDissolve() {
    long g = group(leader, "ZT A", hanoi);
    member(g, second, hanoi, "now()");
    member(g, third, hanoi, "now()");
    stampFor(g, List.of(leader, second, third));

    manage.removeMember(leader, g, second);
    manage.dissolve(leader, g);

    assertThat(
            jdbc.queryForObject(
                "SELECT count(*) FROM stamp WHERE status = 'ACTIVE' AND user_id IN (?, ?)",
                Integer.class,
                second,
                third))
        .isEqualTo(2);
  }

  /** Mã các thông báo của người dùng, cũ trước. */
  private List<String> notifications(long user) {
    return jdbc.queryForList(
        "SELECT notif_type FROM notification WHERE user_id = ? ORDER BY id", String.class, user);
  }

  private MsgCode rejected(Runnable action) {
    return catchThrowableOfType(BusinessException.class, action::run).getMsgCode();
  }

  private long city(String code) {
    return id(
        "INSERT INTO city (code, name, short_name, created_at)"
            + " VALUES (?, ?, 'ZT', now()) RETURNING id",
        code,
        code);
  }

  private long user(String username, String name) {
    return id(
        "INSERT INTO app_user (username, display_name, status) VALUES (?, ?, 'ACTIVE')"
            + " RETURNING id",
        username,
        name);
  }

  private long group(long owner, String name, long city) {
    return create.create(owner, new CreateGroupRequest(name, city, null, null)).id();
  }

  private void member(long group, long user, long city, String joinedAt) {
    jdbc.update(
        "INSERT INTO group_member (group_id, user_id, city_id, role, joined_at)"
            + " VALUES (?, ?, ?, 'MEMBER', "
            + joinedAt
            + ")",
        group,
        user,
        city);
  }

  private long request(long group, long user, long city) {
    return id(
        "INSERT INTO group_join_request (group_id, user_id, city_id, was_removed_before,"
            + " requested_at) VALUES (?, ?, ?, false, now()) RETURNING id",
        group,
        user,
        city);
  }

  private String status(long request) {
    return jdbc.queryForObject(
        "SELECT status FROM group_join_request WHERE id = ?", String.class, request);
  }

  /** Một lượt hoàn thành của nhóm kèm tem cho {@code users}. */
  private void stampFor(long group, List<Long> users) {
    long season =
        id(
            "INSERT INTO season (city_id, name, start_date, end_date) VALUES (?, 'ZT',"
                + " date_trunc('week', now())::date, date_trunc('week', now())::date + 83)"
                + " RETURNING id",
            hanoi);
    long week =
        id(
            "INSERT INTO season_week (season_id, week_no, start_at, end_at)"
                + " VALUES (?, 1, now() - interval '1 day', now() + interval '1 day') RETURNING id",
            season);
    long mission =
        id(
            "INSERT INTO mission (code, city_id, title, description, mission_type, difficulty,"
                + " status) VALUES ('ZT-G', ?, 'X', 'x', 'CITY_FREE', 'EASY', 'READY') RETURNING id",
            hanoi);
    long schedule =
        id(
            "INSERT INTO mission_schedule (season_id, season_week_id, city_id, slot, mission_id)"
                + " VALUES (?, ?, ?, 'EASY', ?) RETURNING id",
            season,
            week,
            hanoi,
            mission);
    long attempt =
        id(
            "INSERT INTO mission_attempt (mission_schedule_id, mission_id, group_id, user_id,"
                + " submit_deadline_at) VALUES (?, ?, ?, ?, now()) RETURNING id",
            schedule,
            mission,
            group,
            leader);
    long completion =
        id(
            "INSERT INTO mission_completion (attempt_id, mission_schedule_id, mission_id,"
                + " season_id, season_week_id, city_id, group_id, submitted_by, completed_at,"
                + " difficulty, points, back_photo_url, face_count)"
                + " VALUES (?, ?, ?, ?, ?, ?, ?, ?, now(), 'EASY', 1, 'zt.jpg', 2) RETURNING id",
            attempt,
            schedule,
            mission,
            season,
            week,
            hanoi,
            group,
            leader);
    for (Long user : users) {
      jdbc.update(
          "INSERT INTO stamp (user_id, mission_id, completion_id, city_id, season_id,"
              + " season_week_id, group_name_snapshot, awarded_at)"
              + " VALUES (?, ?, ?, ?, ?, ?, 'ZT A', now())",
          user,
          mission,
          completion,
          hanoi,
          season,
          week);
    }
  }

  private long id(String sql, Object... args) {
    return jdbc.queryForObject(sql, Long.class, args);
  }
}
