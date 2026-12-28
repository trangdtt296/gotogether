package vn.gotogether.stamps.repository;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

/**
 * Mẫu poster và huy hiệu do admin quản lý (ADM-20). Chỉ gồm mẫu Cơ bản, không có tem hiếm (BR-02).
 */
@Repository
@RequiredArgsConstructor
public class DesignAssetRepository {

  private static final String TEMPLATES =
      """
      SELECT id, name, text_tone, file_url_9x16, file_url_1x1, enabled, created_at
      FROM poster_template WHERE tier = 'BASIC'
      """;

  private static final String BADGES =
      """
      SELECT b.id, b.code, b.name, b.description, b.rule_type, b.rule_threshold, b.enabled,
             b.stamp_icon_id,
             (SELECT count(*) FROM user_badge u WHERE u.badge_id = b.id) AS awarded
      FROM badge b WHERE b.rule_type <> 'RARE_STAMP_COUNT'
      """;

  public static final String CUSTOM_CODE = "CUSTOM_";

  private final JdbcTemplate jdbc;

  /** Hai khóa ảnh cùng trống là mẫu có sẵn, app vẽ theo bộ giao diện. */
  public record TemplateRecord(
      long id,
      String name,
      String textTone,
      String portraitKey,
      String squareKey,
      boolean enabled,
      Instant createdAt) {
    public boolean builtIn() {
      return portraitKey == null;
    }
  }

  public record BadgeRecord(
      long id,
      String code,
      String name,
      String description,
      String ruleType,
      int threshold,
      boolean enabled,
      int awardedCount,
      Long stampIconId) {
    /** Huy hiệu admin tạo có mã {@code CUSTOM_…}, app không có biểu tượng riêng. */
    public boolean builtIn() {
      return !code.startsWith(CUSTOM_CODE);
    }
  }

  public List<TemplateRecord> templates() {
    return jdbc.query(TEMPLATES + " ORDER BY sort_order, id", DesignAssetRepository::template);
  }

  /** BR-01: khóa mọi mẫu để hai người cùng tắt thì không tắt mất mẫu cuối cùng. */
  public List<TemplateRecord> lockTemplates() {
    return jdbc.query(TEMPLATES + " ORDER BY id FOR UPDATE", DesignAssetRepository::template);
  }

  /** Mẫu mới ở trạng thái Tắt, xếp cuối. */
  public long addTemplate(
      String name, String textTone, String portraitKey, String squareKey, String by) {
    return jdbc.queryForObject(
        """
        INSERT INTO poster_template (name, tier, text_tone, file_url_9x16, file_url_1x1, enabled,
                                     sort_order, created_by)
        VALUES (?, 'BASIC', ?, ?, ?, FALSE,
                (SELECT COALESCE(max(sort_order), 0) + 1 FROM poster_template), ?)
        RETURNING id
        """,
        Long.class,
        name,
        textTone,
        portraitKey,
        squareKey,
        by);
  }

  public void updateTemplate(long id, String name, String textTone, String by) {
    jdbc.update(
        "UPDATE poster_template SET name = ?, text_tone = ?, updated_at = now(), updated_by = ?"
            + " WHERE id = ?",
        name,
        textTone,
        by,
        id);
  }

  public void setTemplateEnabled(long id, boolean enabled, String by) {
    jdbc.update(
        "UPDATE poster_template SET enabled = ?, updated_at = now(), updated_by = ? WHERE id = ?",
        enabled,
        by,
        id);
  }

  /** BR-10: bỏ lựa chọn của người đang dùng mẫu rồi xóa. */
  public void deleteTemplate(long id) {
    jdbc.update("UPDATE user_poster_setting SET template_id = NULL WHERE template_id = ?", id);
    jdbc.update("DELETE FROM poster_template WHERE id = ?", id);
  }

  public List<BadgeRecord> badges() {
    return jdbc.query(BADGES + " ORDER BY b.sort_order, b.id", DesignAssetRepository::badge);
  }

  public Optional<BadgeRecord> lockBadge(long id) {
    return jdbc
        .query(BADGES + " AND b.id = ? FOR UPDATE OF b", DesignAssetRepository::badge, id)
        .stream()
        .findFirst();
  }

  /** Huy hiệu mới ở trạng thái Tắt, xếp cuối (BR-09). */
  public long addBadge(
      String code,
      String name,
      String description,
      String ruleType,
      int threshold,
      long stampIconId,
      String by) {
    return jdbc.queryForObject(
        """
        INSERT INTO badge (code, name, description, rule_type, rule_threshold, stamp_icon_id,
                           enabled, sort_order, created_by)
        VALUES (?, ?, ?, ?, ?, ?, FALSE, (SELECT COALESCE(max(sort_order), 0) + 1 FROM badge), ?)
        RETURNING id
        """,
        Long.class,
        code,
        name,
        description,
        ruleType,
        threshold,
        stampIconId,
        by);
  }

  public void updateBadge(BadgeRecord b, String by) {
    jdbc.update(
        """
        UPDATE badge SET name = ?, description = ?, rule_threshold = ?, enabled = ?,
                         stamp_icon_id = ?, updated_at = now(), updated_by = ?
        WHERE id = ?
        """,
        b.name(),
        b.description(),
        b.threshold(),
        b.enabled(),
        b.stampIconId(),
        by,
        b.id());
  }

  /**
   * {@code false} khi đã có người nhận. Gọi sau {@link #lockBadge} để không chạy chồng lúc trao.
   */
  public boolean deleteUnawardedBadge(long id) {
    return jdbc.update(
            """
            DELETE FROM badge b WHERE b.id = ?
              AND NOT EXISTS (SELECT 1 FROM user_badge u WHERE u.badge_id = b.id)
            """,
            id)
        > 0;
  }

  public int awardedCount(long id) {
    return jdbc.queryForObject(
        "SELECT count(*) FROM user_badge WHERE badge_id = ?", Integer.class, id);
  }

  private static TemplateRecord template(ResultSet rs, int row) throws SQLException {
    return new TemplateRecord(
        rs.getLong("id"),
        rs.getString("name"),
        rs.getString("text_tone"),
        rs.getString("file_url_9x16"),
        rs.getString("file_url_1x1"),
        rs.getBoolean("enabled"),
        rs.getTimestamp("created_at").toInstant());
  }

  private static BadgeRecord badge(ResultSet rs, int row) throws SQLException {
    return new BadgeRecord(
        rs.getLong("id"),
        rs.getString("code"),
        rs.getString("name"),
        rs.getString("description"),
        rs.getString("rule_type"),
        rs.getInt("rule_threshold"),
        rs.getBoolean("enabled"),
        rs.getInt("awarded"),
        rs.getObject("stamp_icon_id", Long.class));
  }
}
