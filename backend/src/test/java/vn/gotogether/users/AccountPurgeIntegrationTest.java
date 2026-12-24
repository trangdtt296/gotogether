package vn.gotogether.users;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.Map;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.users.api.UserAccountApi;
import vn.gotogether.users.service.AccountPurgeService;

/**
 * KAN-21: xóa vĩnh viễn và ẩn danh hóa tài khoản hết 30 ngày chờ xóa (APP-42 BR-03, BR-11; QĐ-30),
 * chuyển quyền trưởng nhóm lúc yêu cầu xóa (APP-16 BR-08), thời hạn lưu 90 ngày (NFR-06).
 */
@SpringBootTest
@Transactional
class AccountPurgeIntegrationTest {

  @Autowired AccountPurgeService purges;
  @Autowired UserAccountApi accounts;
  @Autowired JdbcTemplate jdbc;

  long city;
  long gone;
  long early;
  long late;

  @BeforeEach
  void setUp() {
    city =
        id(
            "INSERT INTO city (code, name, short_name, created_at) VALUES ('KAN21-P', 'KAN21 Purge', 'KP', now()) RETURNING id");
    gone = user("kan21_gone");
    early = user("kan21_early");
    late = user("kan21_late");
  }

  @Test
  void BR11_APP42_requestingDeletionHandsLeadershipToEarliestMemberButKeepsSeat() {
    long g = group(gone);
    member(g, late, "now() - interval '1 day'");
    member(g, early, "now() - interval '5 days'");

    accounts.requestDeletion(
        gone,
        UserAccountApi.DeletionSource.APP,
        Instant.now(),
        Instant.now().plus(30, ChronoUnit.DAYS));

    assertThat(leaderOf(g)).isEqualTo(early);
    assertThat(isMember(g, gone)).isTrue();
    assertThat(notifications(early, "MSG-39-11")).isEqualTo(1);
  }

  @Test
  void BR03_APP42_purgeRemovesPersonalDataAndKeepsGroupMemories() {
    long g = group(gone);
    member(g, early, "now() - interval '5 days'");
    long request = due(gone);
    long otherCity =
        id(
            "INSERT INTO city (code, name, short_name, created_at) VALUES ('KAN21-Q', 'KAN21 Other', 'KQ', now()) RETURNING id");
    long other =
        id(
            "INSERT INTO player_group (city_id, name, invite_code, leader_user_id) VALUES (?, 'ZT khác', 'K21Q01', ?) RETURNING id",
            otherCity,
            early);
    jdbc.update(
        "INSERT INTO group_member (group_id, user_id, city_id, role, joined_at) VALUES (?, ?, ?, 'LEADER', now())",
        other,
        early,
        otherCity);
    long joinRequest =
        id(
            "INSERT INTO group_join_request (group_id, user_id, city_id, was_removed_before, requested_at) VALUES (?, ?, ?, false, now()) RETURNING id",
            other,
            gone,
            otherCity);
    long version =
        id(
            "INSERT INTO legal_document_version (doc_type, version_no, content, effective_at) VALUES ('TERMS_PRIVACY', 990, 'x', now()) RETURNING id");
    jdbc.update(
        "INSERT INTO user_consent (user_id, document_version_id, source, consented_at, ip_address) VALUES (?, ?, 'REGISTER', now(), '10.0.0.1')",
        gone,
        version);
    jdbc.update(
        "INSERT INTO user_identity (user_id, provider, provider_subject) VALUES (?, 'GOOGLE', 'zt-sub')",
        gone);
    jdbc.update(
        "INSERT INTO user_device (user_id, device_id, platform) VALUES (?, 'zt-dev', 'IOS')", gone);
    jdbc.update(
        "INSERT INTO user_session (user_id, token_hash, login_method, expires_at) VALUES (?, 'zt-hash', 'PASSWORD', now() + interval '1 day')",
        gone);
    jdbc.update(
        "INSERT INTO security_event_log (user_id, event_type, ip_address) VALUES (?, 'LOGIN_SUCCESS', '10.0.0.1')",
        gone);
    jdbc.update(
        "INSERT INTO email_otp (email_normalized, purpose, code_hash, expires_at) VALUES ('kan21_gone@example.com', 'DELETE_ACCOUNT', 'x', now())");
    jdbc.update(
        "INSERT INTO notification (user_id, notif_type, category, title, body) VALUES (?, 'MSG-39-11', 'ALWAYS', 't', 'b')",
        gone);
    long attempt = attempt(g, gone);

    assertThat(purges.purge(request)).isTrue();

    Map<String, Object> u = jdbc.queryForMap("SELECT * FROM app_user WHERE id = ?", gone);
    assertThat(u.get("status")).isEqualTo("DELETED");
    assertThat(u.get("display_name")).isEqualTo("Người dùng đã rời đi");
    assertThat((String) u.get("anon_ref")).startsWith("Deleted_User_#");
    for (String col :
        new String[] {
          "username",
          "email",
          "email_normalized",
          "password_hash",
          "birth_date_enc",
          "birth_year",
          "gender",
          "avatar_url"
        }) {
      assertThat(u.get(col)).as(col).isNull();
    }
    assertThat(count("user_identity", gone)).isZero();
    assertThat(count("user_device", gone)).isZero();
    assertThat(count("user_session", gone)).isZero();
    assertThat(count("security_event_log", gone)).isZero();
    assertThat(count("notification", gone)).isZero();
    assertThat(
            jdbc.queryForObject(
                "SELECT COUNT(*) FROM email_otp WHERE email_normalized = 'kan21_gone@example.com'",
                Integer.class))
        .isZero();
    // Bản ghi đồng ý giữ ở dạng ẩn danh
    Map<String, Object> consent =
        jdbc.queryForMap(
            "SELECT user_id, anon_ref, ip_address FROM user_consent WHERE document_version_id = ?",
            version);
    assertThat(consent.get("user_id")).isNull();
    assertThat(consent.get("anon_ref")).isEqualTo(u.get("anon_ref"));
    assertThat(consent.get("ip_address")).isNull();
    // Lượt làm còn, tọa độ mất
    assertThat(
            jdbc.queryForMap(
                    "SELECT latitude, longitude FROM mission_attempt WHERE id = ?", attempt)
                .values())
        .containsOnlyNulls();
    // Rời nhóm, quyền trưởng nhóm sang người còn lại; nhóm không giải tán
    assertThat(isMember(g, gone)).isFalse();
    assertThat(
            jdbc.queryForObject(
                "SELECT leave_reason FROM group_member WHERE group_id = ? AND user_id = ?",
                String.class,
                g,
                gone))
        .isEqualTo("ACCOUNT_DELETED");
    assertThat(leaderOf(g)).isEqualTo(early);
    assertThat(groupStatus(g)).isEqualTo("ACTIVE");
    assertThat(
            jdbc.queryForObject(
                "SELECT status FROM group_join_request WHERE id = ?", String.class, joinRequest))
        .isEqualTo("CANCELLED");
    assertThat(
            jdbc.queryForObject(
                "SELECT status FROM account_deletion_request WHERE id = ?", String.class, request))
        .isEqualTo("COMPLETED");
    // Email, tên đăng nhập được giải phóng: đăng ký lại được
    jdbc.update(
        "INSERT INTO app_user (username, email_normalized, status) VALUES ('kan21_gone', 'kan21_gone@example.com', 'ACTIVE')");
  }

  @Test
  void BR03_APP42_lastMemberPurgedDissolvesGroup() {
    long g = group(gone);
    long request = due(gone);

    purges.purge(request);

    assertThat(groupStatus(g)).isEqualTo("DISSOLVED");
  }

  @Test
  void BR15_APP03_restoredOrNotYetDueAccountIsNotPurged() {
    long restored = due(gone);
    jdbc.update("UPDATE account_deletion_request SET status = 'CANCELLED' WHERE id = ?", restored);
    jdbc.update("UPDATE app_user SET status = 'ACTIVE' WHERE id = ?", gone);
    long notDue =
        id(
            "INSERT INTO account_deletion_request (user_id, source, purge_after) VALUES (?, 'APP', now() + interval '1 day') RETURNING id",
            early);
    jdbc.update("UPDATE app_user SET status = 'PENDING_DELETION' WHERE id = ?", early);

    assertThat(purges.dueRequests()).doesNotContain(restored, notDue);
    assertThat(purges.purge(restored)).isFalse();
    assertThat(purges.purge(notDue)).isFalse();
    assertThat(
            jdbc.queryForObject("SELECT username FROM app_user WHERE id = ?", String.class, gone))
        .isEqualTo("kan21_gone");
  }

  @Test
  void BR12_APP49_dangKyBangEmailCuaTaiKhoanHet30NgayThiXoaNgayTaiKhoanCu() {
    due(gone);

    // Đăng ký kiểm tra email bằng tra cứu này (RegisterEmailService)
    assertThat(accounts.findByEmailNormalized("kan21_gone@example.com")).isEmpty();

    assertThat(jdbc.queryForObject("SELECT status FROM app_user WHERE id = ?", String.class, gone))
        .isEqualTo("DELETED");
  }

  @Test
  void BR15_APP03_dangNhapTaiKhoanHet30NgayThiNhuKhongTonTai_conTrong30NgayThiVanHoiKhoiPhuc() {
    due(gone);
    jdbc.update("UPDATE app_user SET status = 'PENDING_DELETION' WHERE id = ?", early);
    jdbc.update(
        "INSERT INTO account_deletion_request (user_id, source, purge_after)"
            + " VALUES (?, 'APP', now() + interval '10 days')",
        early);

    assertThat(accounts.findForPasswordLogin("kan21_gone")).isEmpty();
    assertThat(accounts.findForPasswordLogin("kan21_early")).isPresent();
  }

  // ---------------------------------------------------------------- dữ liệu mẫu

  private long user(String username) {
    return id(
        "INSERT INTO app_user (username, email, email_normalized, display_name, gender, birth_year, avatar_url, status) VALUES (?, ?, ?, ?, 'FEMALE', 2000, 'avatars/zt.jpg', 'ACTIVE') RETURNING id",
        username,
        username + "@example.com",
        username + "@example.com",
        "ZT " + username);
  }

  private long group(long leader) {
    long g =
        id(
            "INSERT INTO player_group (city_id, name, invite_code, leader_user_id) VALUES (?, 'ZT nhóm', 'K21P' || lpad(floor(random() * 100)::int::text, 2, '0'), ?) RETURNING id",
            city,
            leader);
    jdbc.update(
        "INSERT INTO group_member (group_id, user_id, city_id, role, joined_at) VALUES (?, ?, ?, 'LEADER', now() - interval '10 days')",
        g,
        leader,
        city);
    return g;
  }

  private void member(long group, long user, String joinedAt) {
    jdbc.update(
        "INSERT INTO group_member (group_id, user_id, city_id, role, joined_at) VALUES (?, ?, ?, 'MEMBER', "
            + joinedAt
            + ")",
        group,
        user,
        city);
  }

  /** Yêu cầu xóa đã quá 30 ngày. */
  private long due(long user) {
    jdbc.update("UPDATE app_user SET status = 'PENDING_DELETION' WHERE id = ?", user);
    return id(
        "INSERT INTO account_deletion_request (user_id, source, purge_after) VALUES (?, 'APP', now() - interval '1 minute') RETURNING id",
        user);
  }

  private long attempt(long group, long user) {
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
            "INSERT INTO mission (code, city_id, title, description, mission_type, difficulty, status) VALUES ('KAN21-P1', ?, 'X', 'x', 'CITY_FREE', 'EASY', 'READY') RETURNING id",
            city);
    long schedule =
        id(
            "INSERT INTO mission_schedule (season_id, season_week_id, city_id, slot, mission_id) VALUES (?, ?, ?, 'EASY', ?) RETURNING id",
            season,
            week,
            city,
            mission);
    return id(
        "INSERT INTO mission_attempt (mission_schedule_id, mission_id, group_id, user_id, submit_deadline_at, latitude, longitude, accuracy_m) VALUES (?, ?, ?, ?, now(), 21.03, 105.85, 8) RETURNING id",
        schedule,
        mission,
        group,
        user);
  }

  private long leaderOf(long group) {
    return jdbc.queryForObject(
        "SELECT user_id FROM group_member WHERE group_id = ? AND left_at IS NULL AND role = 'LEADER'",
        Long.class,
        group);
  }

  private boolean isMember(long group, long user) {
    return jdbc.queryForObject(
            "SELECT COUNT(*) FROM group_member WHERE group_id = ? AND user_id = ? AND left_at IS NULL",
            Integer.class,
            group,
            user)
        > 0;
  }

  private String groupStatus(long group) {
    return jdbc.queryForObject("SELECT status FROM player_group WHERE id = ?", String.class, group);
  }

  private int notifications(long user, String type) {
    return jdbc.queryForObject(
        "SELECT COUNT(*) FROM notification WHERE user_id = ? AND notif_type = ?",
        Integer.class,
        user,
        type);
  }

  private int count(String table, long user) {
    return jdbc.queryForObject(
        "SELECT COUNT(*) FROM " + table + " WHERE user_id = ?", Integer.class, user);
  }

  private long id(String sql, Object... args) {
    return jdbc.queryForObject(sql, Long.class, args);
  }
}
