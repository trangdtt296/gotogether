package vn.gotogether.stamps.repository;

import java.time.Instant;
import java.util.Collection;
import java.util.List;
import java.util.Optional;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

/** Dữ liệu cho Poster cuối mùa (APP-25). */
@Repository
@RequiredArgsConstructor
public class PosterRepository {

  private final JdbcTemplate jdbc;

  public record SeasonRow(long id, String name, boolean finalized) {}

  public record PhotoRow(
      long stampId, long missionId, String difficulty, int weekNo, Instant awardedAt) {}

  public record SettingRow(String aspect, String selectedStampIdsJson, Long templateId) {}

  public record TemplateRow(
      long id, String name, String textTone, String portraitKey, String squareKey) {}

  public Optional<SeasonRow> season(long cityId, long seasonId) {
    return jdbc
        .query(
            """
            SELECT id, name, finalized_at IS NOT NULL AS finalized FROM season
            WHERE id = ? AND city_id = ? AND NOT deleted AND published_at IS NOT NULL
            """,
            (rs, i) ->
                new SeasonRow(rs.getLong("id"), rs.getString("name"), rs.getBoolean("finalized")),
            seasonId,
            cityId)
        .stream()
        .findFirst();
  }

  public String displayName(long userId) {
    return jdbc
        .queryForList("SELECT display_name FROM app_user WHERE id = ?", String.class, userId)
        .stream()
        .findFirst()
        .orElse("");
  }

  /** BR-01: số tem còn hiệu lực trong mùa ở thành phố (lượt bị hủy không tính). */
  public int stampCount(long userId, long seasonId, boolean rareOnly) {
    Integer n =
        jdbc.queryForObject(
            "SELECT COUNT(*) FROM stamp WHERE user_id = ? AND season_id = ? AND status = 'ACTIVE'"
                + (rareOnly ? " AND is_rare" : ""),
            Integer.class,
            userId,
            seasonId);
    return n == null ? 0 : n;
  }

  /**
   * BR-07: ảnh kép gắn với các tem của người dùng trong mùa, gồm cả tem đạt ở nhóm đã rời. Ảnh bị
   * ẩn do vi phạm không có (E1).
   */
  public List<PhotoRow> photos(long userId, long seasonId) {
    return jdbc.query(
        """
        SELECT t.id, t.mission_id, c.difficulty, w.week_no, t.awarded_at
        FROM stamp t
        JOIN mission_completion c ON c.id = t.completion_id
        JOIN season_week w ON w.id = t.season_week_id
        WHERE t.user_id = ? AND t.season_id = ? AND t.status = 'ACTIVE'
          AND c.status = 'VALID' AND NOT c.photo_hidden
        ORDER BY w.week_no, t.awarded_at, t.id
        """,
        (rs, i) ->
            new PhotoRow(
                rs.getLong("id"),
                rs.getLong("mission_id"),
                rs.getString("difficulty"),
                rs.getInt("week_no"),
                rs.getTimestamp("awarded_at").toInstant()),
        userId,
        seasonId);
  }

  /** Nhóm người dùng đã có lượt hoàn thành trong mùa, kể cả nhóm đã rời (BR-04). */
  public List<Long> groupIds(long userId, long seasonId) {
    return jdbc.queryForList(
        """
        SELECT DISTINCT c.group_id FROM completion_participant p
        JOIN mission_completion c ON c.id = p.completion_id
        WHERE p.user_id = ? AND c.season_id = ? AND c.status = 'VALID'
        """,
        Long.class,
        userId,
        seasonId);
  }

  public Optional<SettingRow> setting(long userId, long seasonId, long cityId) {
    return jdbc
        .query(
            """
            SELECT aspect, selected_stamp_ids::text AS ids, template_id FROM user_poster_setting
            WHERE user_id = ? AND season_id = ? AND city_id = ?
            """,
            (rs, i) ->
                new SettingRow(
                    rs.getString("aspect"),
                    rs.getString("ids"),
                    rs.getObject("template_id", Long.class)),
            userId,
            seasonId,
            cityId)
        .stream()
        .findFirst();
  }

  /** BR-06: lưu theo User ID. {@code templateId} trống thì giữ mẫu đã chọn trước đó. */
  public void saveSetting(
      long userId,
      long seasonId,
      long cityId,
      String aspect,
      String selectedStampIdsJson,
      Long templateId) {
    jdbc.update(
        """
        INSERT INTO user_poster_setting (user_id, season_id, city_id, aspect, selected_stamp_ids,
                                         template_id, updated_at)
        VALUES (?, ?, ?, ?, ?::jsonb, ?, now())
        ON CONFLICT (user_id, season_id, city_id)
        DO UPDATE SET aspect = EXCLUDED.aspect, selected_stamp_ids = EXCLUDED.selected_stamp_ids,
                      template_id = COALESCE(EXCLUDED.template_id,
                                             user_poster_setting.template_id),
                      updated_at = now()
        """,
        userId,
        seasonId,
        cityId,
        aspect,
        selectedStampIdsJson,
        templateId);
  }

  /** BR-09: MVP chỉ có mẫu miễn phí. */
  public List<TemplateRow> basicTemplates() {
    return jdbc.query(
        """
        SELECT id, name, text_tone, file_url_9x16, file_url_1x1
        FROM poster_template WHERE enabled AND tier = 'BASIC'
        ORDER BY sort_order, id
        """,
        (rs, i) ->
            new TemplateRow(
                rs.getLong("id"),
                rs.getString("name"),
                rs.getString("text_tone"),
                rs.getString("file_url_9x16"),
                rs.getString("file_url_1x1")));
  }

  /** Khóa lưu trữ ảnh của tem thuộc người dùng; rỗng nếu không phải của họ hoặc ảnh bị ẩn. */
  public Optional<String> photoKey(long userId, long stampId) {
    return jdbc
        .queryForList(
            """
            SELECT c.back_photo_url FROM stamp t JOIN mission_completion c ON c.id = t.completion_id
            WHERE t.id = ? AND t.user_id = ? AND t.status = 'ACTIVE'
              AND c.status = 'VALID' AND NOT c.photo_hidden
            """,
            String.class,
            stampId,
            userId)
        .stream()
        .findFirst();
  }

  /** Người dùng có từ [min] tem trong mùa, để gửi thông báo poster sẵn sàng (BR-02). */
  public List<Long> usersWithMinStamps(long seasonId, int min) {
    return jdbc.queryForList(
        """
        SELECT user_id FROM stamp WHERE season_id = ? AND status = 'ACTIVE'
        GROUP BY user_id HAVING COUNT(*) >= ?
        """,
        Long.class,
        seasonId,
        min);
  }

  public boolean ownsAll(long userId, long seasonId, Collection<Long> stampIds) {
    return photos(userId, seasonId).stream().map(PhotoRow::stampId).toList().containsAll(stampIds);
  }
}
