package vn.gotogether.checkins.service;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.Map;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;

/** KAN-21, NFR-06: tọa độ check-in quá {@code system.data_retention_days} ngày thì xóa. */
@SpringBootTest
@Transactional
class CheckinLocationRetentionJobIntegrationTest {

  @Autowired CheckinLocationRetentionJob job;
  @Autowired JdbcTemplate jdbc;
  @Autowired SystemParameterApi parameters;

  @Test
  void NFR06_clearsCoordinatesOlderThanRetentionAndKeepsAttempt() {
    int days = parameters.getInt(ParamKey.SYSTEM_DATA_RETENTION_DAYS);
    long city =
        id(
            "INSERT INTO city (code, name, short_name, created_at) VALUES ('KAN21-R', 'KAN21 Retention', 'KR', now()) RETURNING id");
    long user =
        id(
            "INSERT INTO app_user (username, display_name, status) VALUES ('kan21_r', 'ZT', 'ACTIVE') RETURNING id");
    long group =
        id(
            "INSERT INTO player_group (city_id, name, invite_code, leader_user_id) VALUES (?, 'ZT', 'K21R01', ?) RETURNING id",
            city,
            user);
    long season =
        id(
            "INSERT INTO season (city_id, name, start_date, end_date) VALUES (?, 'ZT', date_trunc('week', now())::date, date_trunc('week', now())::date + 83) RETURNING id",
            city);
    long week =
        id(
            "INSERT INTO season_week (season_id, week_no, start_at, end_at) VALUES (?, 1, now() - interval '1 day', now() + interval '1 day') RETURNING id",
            season);
    long mission =
        id(
            "INSERT INTO mission (code, city_id, title, description, mission_type, difficulty, status) VALUES ('KAN21-R1', ?, 'X', 'x', 'CITY_FREE', 'EASY', 'READY') RETURNING id",
            city);
    long schedule =
        id(
            "INSERT INTO mission_schedule (season_id, season_week_id, city_id, slot, mission_id) VALUES (?, ?, ?, 'EASY', ?) RETURNING id",
            season,
            week,
            city,
            mission);
    String insert =
        "INSERT INTO mission_attempt (mission_schedule_id, mission_id, group_id, user_id, submit_deadline_at, latitude, longitude, accuracy_m, checkin_at) VALUES (?, ?, ?, ?, now(), 21.03, 105.85, 8, now() - make_interval(days => ?)) RETURNING id";
    long old = id(insert, schedule, mission, group, user, days + 1);
    long recent = id(insert, schedule, mission, group, user, days - 1);

    job.clearExpired();

    assertThat(coords(old).values()).containsOnlyNulls();
    assertThat(coords(recent).get("latitude")).isNotNull();
  }

  private Map<String, Object> coords(long attempt) {
    return jdbc.queryForMap(
        "SELECT latitude, longitude, accuracy_m FROM mission_attempt WHERE id = ?", attempt);
  }

  private long id(String sql, Object... args) {
    return jdbc.queryForObject(sql, Long.class, args);
  }
}
