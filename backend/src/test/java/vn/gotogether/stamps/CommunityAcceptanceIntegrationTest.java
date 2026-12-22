package vn.gotogether.stamps;

import static org.assertj.core.api.Assertions.assertThat;

import java.sql.Timestamp;
import java.time.Instant;
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;
import java.util.List;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.system.CapturedOutput;
import org.springframework.boot.test.system.OutputCaptureExtension;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.leaderboard.dto.response.LeaderboardResponse.LeaderboardEntry;
import vn.gotogether.leaderboard.service.LeaderboardService;
import vn.gotogether.proposals.dto.request.ProposalDecisionRequest;
import vn.gotogether.proposals.dto.request.ProposalDecisionRequest.Decision;
import vn.gotogether.proposals.service.ProposalReviewService;
import vn.gotogether.stamps.api.StampApi;
import vn.gotogether.stamps.service.BadgeService;

/** AT phía máy chủ của APP-26, 27, 31 trên database thật. Rollback sau test. */
@SpringBootTest
@Transactional
@ExtendWith(OutputCaptureExtension.class)
class CommunityAcceptanceIntegrationTest {

  @Autowired BadgeService badges;
  @Autowired LeaderboardService leaderboard;
  @Autowired ProposalReviewService review;
  @Autowired StampApi stamps;
  @Autowired vn.gotogether.stamps.service.CityStampService cityStamps;
  @Autowired JdbcTemplate jdbc;

  long city;
  long season;
  int sequence;

  @BeforeEach
  void setUp() {
    city =
        id(
            "INSERT INTO city (code, name, short_name, created_at)"
                + " VALUES ('ZT-COMM', 'ZT Community', 'ZT', now()) RETURNING id");
    LocalDate start = LocalDate.now().minusDays(8);
    season =
        id(
            "INSERT INTO season (city_id, name, start_date, end_date, published_at)"
                + " VALUES (?, 'ZT', ?, ?, now()) RETURNING id",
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
  void AT_04_APP26_firstStampAwardsFirstTripOnceWithNotification(CapturedOutput output) {
    long user = user("zt_b1");
    complete(mission(week(1), "EASY"), group("ZT A", user), user, "EASY", Instant.now());

    badges.evaluate(user);
    badges.evaluate(user);

    assertThat(badgeCodes(user)).containsExactly("FIRST_TRIP");
    // Mục 12: badge_earned ghi một lần, kèm mã huy hiệu
    assertThat(output.getOut().split("event=badge_earned badge=FIRST_TRIP", -1)).hasSize(2);
    assertThat(
            jdbc.queryForList(
                "SELECT target_params ->> 'route' FROM notification"
                    + " WHERE user_id = ? AND notif_type = 'MSG-26-01'",
                String.class,
                user))
        .containsExactly("/me/collection");
  }

  @Test
  void AT_05_APP26_stampsAndBadgesRemainAfterGroupIsDissolved() {
    long user = user("zt_b2");
    long group = group("ZT A", user);
    complete(mission(week(1), "EASY"), group, user, "EASY", Instant.now());
    badges.evaluate(user);

    jdbc.update(
        "UPDATE player_group SET status = 'DISSOLVED', dissolved_at = now() WHERE id = ?", group);
    badges.evaluate(user);

    assertThat(badges.metrics(user).totals().stamps()).isEqualTo(1);
    assertThat(badgeCodes(user)).containsExactly("FIRST_TRIP");
  }

  @Test
  void AT_06_APP26_cityOpenedMidSeasonDoesNotAwardFullSeason() {
    long user = user("zt_b3");
    // Tuần 1 chưa có nhiệm vụ (thành phố chưa mở), có tem ở cả 3 tuần còn lại
    long group = group("ZT A", user);
    for (int no = 2; no <= 4; no++) {
      complete(mission(week(no), "EASY"), group, user, "EASY", Instant.now());
    }

    badges.evaluate(user);

    assertThat(badgeCodes(user)).doesNotContain("FULL_SEASON");
  }

  @Test
  void AT_02_APP27_tiesAreBrokenByTimeThenHardCountThenGroupAge() {
    long week = week(1);
    Instant early = Instant.now().minus(3, ChronoUnit.HOURS);
    Instant late = Instant.now().minus(1, ChronoUnit.HOURS);
    // Cả bốn nhóm đều 3 điểm
    long slow = group("ZT Chậm", user("zt_r1"), 40);
    long easyOnly = group("ZT Ít Khó", user("zt_r2"), 10);
    long hardNew = group("ZT Khó Mới", user("zt_r3"), 20);
    long hardOld = group("ZT Khó Cũ", user("zt_r4"), 30);
    long hard = mission(week, "HARD");
    long easy = mission(week, "EASY");
    long medium = mission(week, "MEDIUM");
    complete(hard, slow, leaderOf(slow), "HARD", late);
    complete(easy, easyOnly, leaderOf(easyOnly), "EASY", early);
    complete(medium, easyOnly, leaderOf(easyOnly), "MEDIUM", early);
    complete(hard, hardNew, leaderOf(hardNew), "HARD", early);
    complete(hard, hardOld, leaderOf(hardOld), "HARD", early);

    assertThat(ranking())
        .extracting(LeaderboardEntry::groupId)
        .containsExactly(hardOld, hardNew, easyOnly, slow);
  }

  @Test
  void AT_07_APP27_groupDissolvedMidSeasonLeavesTheRunningBoard() {
    long week = week(1);
    long top = group("ZT Đầu", user("zt_d1"));
    long next = group("ZT Sau", user("zt_d2"));
    complete(mission(week, "HARD"), top, leaderOf(top), "HARD", Instant.now());
    complete(mission(week, "EASY"), next, leaderOf(next), "EASY", Instant.now());

    jdbc.update(
        "UPDATE player_group SET status = 'DISSOLVED', dissolved_at = now() - interval '1 second'"
            + " WHERE id = ?",
        top);

    assertThat(ranking())
        .extracting(LeaderboardEntry::groupId, LeaderboardEntry::rank)
        .containsExactly(org.assertj.core.groups.Tuple.tuple(next, 1));
  }

  @Test
  void AT_05_APP31_statusChangeNotifiesSenderWithLinkToProposal() {
    long sender = user("zt_p1");
    long admin =
        id(
            "INSERT INTO admin_account (email, full_name, role, status)"
                + " VALUES ('zt-review@test.invalid', 'ZT', 'ADMIN', 'ACTIVE') RETURNING id");
    long proposal =
        id(
            "INSERT INTO mission_proposal (user_id, city_id, title, description, location_type)"
                + " VALUES (?, ?, 'ZT đề xuất', 'Mô tả đề xuất thử nghiệm', 'CITY_FREE')"
                + " RETURNING id",
            sender,
            city);

    review.decide(
        proposal,
        new ProposalDecisionRequest(Decision.NEEDS_INFO, "Bạn ghi rõ địa điểm nhé", null),
        new ProposalReviewService.Actor(admin, "ADMIN", "127.0.0.1"));

    assertThat(
            jdbc.queryForList(
                "SELECT target_params ->> 'route' FROM notification"
                    + " WHERE user_id = ? AND notif_type = 'MSG-31-01'",
                String.class,
                sender))
        .containsExactly("/me/proposals/" + proposal);
  }

  @Test
  void AT_01_02_11_APP45_onlyStartedWeeksAreListedNewestFirst_totalsCountStamps() {
    long user = user("zt_c1");
    long group = group("ZT A", user);
    complete(mission(week(1), "EASY"), group, user, "EASY", Instant.now());
    complete(mission(week(2), "HARD"), group, user, "HARD", Instant.now());

    var res = cityStamps.cityStamps(user, city, null);

    // Tuần 3, 4 chưa bắt đầu nên không hiện; mới nhất ở trên
    assertThat(res.weeks()).extracting(w -> w.weekNo()).containsExactly(2, 1);
    assertThat(res.stampCount()).isEqualTo(2);
    assertThat(res.seasonCount()).isEqualTo(1);
    assertThat(res.seasonId()).isEqualTo(season);
    // Mỗi tuần 3 ô thường, ô chưa có tem để trống
    assertThat(res.weeks().getFirst().slots())
        .extracting(sl -> sl.difficulty())
        .containsExactly("EASY", "MEDIUM", "HARD");
    assertThat(res.weeks().getFirst().slots().get(2).missionId()).isNotNull();
    assertThat(res.weeks().getFirst().slots().get(0).missionId()).isNull();
  }

  @Test
  void AT_05_APP45_seasonFilterHasSeasonsWithStampsAndTheRunningSeason() {
    long user = user("zt_c2");
    long group = group("ZT A", user);
    complete(mission(week(1), "EASY"), group, user, "EASY", Instant.now());
    // Mùa cũ đã kết thúc, không có tem: không nằm trong bộ lọc
    long old =
        id(
            "INSERT INTO season (city_id, name, start_date, end_date, published_at)"
                + " VALUES (?, 'ZT cũ', ?, ?, now()) RETURNING id",
            city,
            LocalDate.now().minusDays(200),
            LocalDate.now().minusDays(173));
    for (int no = 1; no <= 4; no++) {
      jdbc.update(
          "INSERT INTO season_week (season_id, week_no, start_at, end_at)"
              + " VALUES (?, ?, now() - make_interval(days => ?), now() - make_interval(days => ?))",
          old,
          no,
          200 - (no - 1) * 7,
          200 - no * 7);
    }

    var res = cityStamps.cityStamps(user, city, null);

    assertThat(res.seasons()).extracting(s -> s.id()).containsExactly(season);
  }

  @Test
  void AT_09_APP45_leftOrDissolvedGroup_stampsStillShown() {
    long user = user("zt_c3");
    long group = group("ZT A", user);
    complete(mission(week(1), "EASY"), group, user, "EASY", Instant.now());
    jdbc.update(
        "UPDATE player_group SET status = 'DISSOLVED', dissolved_at = now() WHERE id = ?", group);

    var res = cityStamps.cityStamps(user, city, null);

    assertThat(res.stampCount()).isEqualTo(1);
    assertThat(res.weeks().getLast().slots().getFirst().missionId()).isNotNull();
  }

  @Test
  void AT_10_APP45_seasonWithoutStamps_hasEmptyGridButStillListsStartedWeeks() {
    long user = user("zt_c4");

    var res = cityStamps.cityStamps(user, city, null);

    assertThat(res.stampCount()).isZero();
    assertThat(res.weeks())
        .allSatisfy(w -> assertThat(w.slots()).allMatch(sl -> sl.missionId() == null));
  }

  private List<LeaderboardEntry> ranking() {
    return leaderboard.leaderboard(user("zt_viewer"), city, season).entries();
  }

  private List<String> badgeCodes(long user) {
    return jdbc.queryForList(
        "SELECT b.code FROM user_badge u JOIN badge b ON b.id = u.badge_id WHERE u.user_id = ?",
        String.class,
        user);
  }

  private long week(int no) {
    return id("SELECT id FROM season_week WHERE season_id = ? AND week_no = ?", season, no);
  }

  private long mission(long week, String difficulty) {
    long mission =
        id(
            "INSERT INTO mission (code, city_id, title, description, mission_type, difficulty,"
                + " status) VALUES (?, ?, 'X', 'x', 'CITY_FREE', ?, 'READY') RETURNING id",
            "ZT-C" + ++sequence,
            city,
            difficulty);
    jdbc.update(
        "INSERT INTO mission_schedule (season_id, season_week_id, city_id, slot, mission_id)"
            + " VALUES (?, ?, ?, ?, ?)",
        season,
        week,
        city,
        difficulty,
        mission);
    return mission;
  }

  private long user(String name) {
    return id(
        "INSERT INTO app_user (username, status) VALUES (?, 'ACTIVE') RETURNING id",
        name + "_" + ++sequence);
  }

  private long group(String name, long leader) {
    return group(name, leader, 1);
  }

  /** {@code ageDays} lớn hơn là nhóm được tạo sớm hơn. */
  private long group(String name, long leader, int ageDays) {
    return id(
        "INSERT INTO player_group (city_id, name, invite_code, leader_user_id, created_at)"
            + " VALUES (?, ?, ?, ?, now() - make_interval(days => ?)) RETURNING id",
        city,
        name,
        "ZTC" + ++sequence,
        leader,
        ageDays);
  }

  private long leaderOf(long group) {
    return id("SELECT leader_user_id FROM player_group WHERE id = ?", group);
  }

  private void complete(long mission, long group, long sender, String difficulty, Instant at) {
    long schedule = id("SELECT id FROM mission_schedule WHERE mission_id = ?", mission);
    long week = id("SELECT season_week_id FROM mission_schedule WHERE id = ?", schedule);
    int points = "HARD".equals(difficulty) ? 3 : "MEDIUM".equals(difficulty) ? 2 : 1;
    long attempt =
        id(
            "INSERT INTO mission_attempt (mission_schedule_id, mission_id, group_id, user_id,"
                + " submit_deadline_at) VALUES (?, ?, ?, ?, now()) RETURNING id",
            schedule,
            mission,
            group,
            sender);
    long completion =
        id(
            "INSERT INTO mission_completion (attempt_id, mission_schedule_id, mission_id,"
                + " season_id, season_week_id, city_id, group_id, submitted_by, completed_at,"
                + " difficulty, points, back_photo_url, face_count)"
                + " VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'zt.jpg', 2) RETURNING id",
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
    stamps.award(
        new StampApi.Award(completion, mission, city, season, week, "ZT", at, List.of(sender)));
  }

  private long id(String sql, Object... args) {
    return jdbc.queryForObject(sql, Long.class, args);
  }
}
