package vn.gotogether.stamps;

import static org.assertj.core.api.Assertions.assertThat;

import java.sql.Timestamp;
import java.time.DayOfWeek;
import java.time.Instant;
import java.time.LocalDate;
import java.time.temporal.TemporalAdjusters;
import java.util.List;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.stamps.api.StampApi;

/** APP-19 BR-10 trên database thật. Rollback sau test. */
@SpringBootTest
@Transactional
class StampAwardIntegrationTest {

  @Autowired StampApi stamps;
  @Autowired JdbcTemplate jdbc;

  @Test
  void AT_05_APP19_AT_09_APP22_memberWhoSwitchedGroupGetsNoSecondStamp() {
    long city =
        id(
            "INSERT INTO city (code, name, short_name, created_at)"
                + " VALUES ('ZT-STAMP', 'ZT Stamp', 'ZT', now()) RETURNING id");
    LocalDate monday = LocalDate.now().with(TemporalAdjusters.previousOrSame(DayOfWeek.MONDAY));
    long season =
        id(
            "INSERT INTO season (city_id, name, start_date, end_date) VALUES (?, 'ZT', ?, ?)"
                + " RETURNING id",
            city,
            monday,
            monday.plusDays(83));
    long week =
        id(
            "INSERT INTO season_week (season_id, week_no, start_at, end_at)"
                + " VALUES (?, 1, now() - interval '1 day', now() + interval '1 day') RETURNING id",
            season);
    long mission =
        id(
            "INSERT INTO mission (code, city_id, title, description, mission_type, difficulty,"
                + " status) VALUES ('ZT-X', ?, 'X', 'x', 'CITY_FREE', 'EASY', 'READY') RETURNING id",
            city);
    long schedule =
        id(
            "INSERT INTO mission_schedule (season_id, season_week_id, city_id, slot, mission_id)"
                + " VALUES (?, ?, ?, 'EASY', ?) RETURNING id",
            season,
            week,
            city,
            mission);
    long e = id("INSERT INTO app_user (username, status) VALUES ('zt_e', 'ACTIVE') RETURNING id");
    long f = id("INSERT INTO app_user (username, status) VALUES ('zt_f', 'ACTIVE') RETURNING id");

    var target = new Target(city, season, week, mission, schedule);
    complete(target, group(city, "ZT A", "ZTSTA1", e), e, List.of(e));
    // E đã rời nhóm A, sang nhóm B cùng thành phố
    complete(target, group(city, "ZT B", "ZTSTB1", f), f, List.of(e, f));

    assertThat(count("SELECT count(*) FROM mission_completion WHERE mission_id = ?", mission))
        .isEqualTo(2);
    assertThat(count("SELECT count(*) FROM stamp WHERE user_id = ?", e)).isEqualTo(1);
    assertThat(count("SELECT count(*) FROM stamp WHERE user_id = ?", f)).isEqualTo(1);
  }

  private record Target(long city, long season, long week, long mission, long schedule) {}

  private long group(long city, String name, String code, long leader) {
    return id(
        "INSERT INTO player_group (city_id, name, invite_code, leader_user_id)"
            + " VALUES (?, ?, ?, ?) RETURNING id",
        city,
        name,
        code,
        leader);
  }

  private void complete(Target t, long group, long sender, List<Long> members) {
    Instant now = Instant.now();
    long attempt =
        id(
            "INSERT INTO mission_attempt (mission_schedule_id, mission_id, group_id, user_id,"
                + " submit_deadline_at) VALUES (?, ?, ?, ?, now()) RETURNING id",
            t.schedule(),
            t.mission(),
            group,
            sender);
    long completion =
        id(
            "INSERT INTO mission_completion (attempt_id, mission_schedule_id, mission_id,"
                + " season_id, season_week_id, city_id, group_id, submitted_by, completed_at,"
                + " difficulty, points, back_photo_url, face_count)"
                + " VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 'EASY', 1, 'zt.jpg', 2) RETURNING id",
            attempt,
            t.schedule(),
            t.mission(),
            t.season(),
            t.week(),
            t.city(),
            group,
            sender,
            Timestamp.from(now));
    stamps.award(
        new StampApi.Award(
            completion, t.mission(), t.city(), t.season(), t.week(), "ZT", now, members));
  }

  private long id(String sql, Object... args) {
    return jdbc.queryForObject(sql, Long.class, args);
  }

  private int count(String sql, Object... args) {
    return jdbc.queryForObject(sql, Integer.class, args);
  }
}
