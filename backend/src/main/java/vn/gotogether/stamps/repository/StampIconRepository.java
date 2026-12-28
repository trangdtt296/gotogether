package vn.gotogether.stamps.repository;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

/** Danh sách hình tem (ADM-20 tab Tem). Không có lệnh xóa: hình chỉ được tắt (BR-07). */
@Repository
@RequiredArgsConstructor
public class StampIconRepository {

  private static final String SELECT =
      """
      SELECT i.id, i.icon_key, i.name, i.file_url, i.enabled, i.created_at,
             (SELECT count(*) FROM mission m WHERE m.stamp_icon_id = i.id AND NOT m.deleted)
               AS missions
      FROM stamp_icon i
      """;

  private final JdbcTemplate jdbc;

  /** Không có tệp là hình có sẵn, web và app vẽ theo khóa. */
  public record IconRecord(
      long id,
      String key,
      String name,
      String fileKey,
      boolean enabled,
      int missionCount,
      Instant createdAt) {
    public boolean builtIn() {
      return fileKey == null;
    }
  }

  public List<IconRecord> icons() {
    return jdbc.query(SELECT + " ORDER BY i.sort_order, i.id", StampIconRepository::icon);
  }

  public Optional<IconRecord> find(long id) {
    return jdbc.query(SELECT + " WHERE i.id = ?", StampIconRepository::icon, id).stream()
        .findFirst();
  }

  public Optional<IconRecord> lock(long id) {
    return jdbc
        .query(SELECT + " WHERE i.id = ? FOR UPDATE OF i", StampIconRepository::icon, id)
        .stream()
        .findFirst();
  }

  /** Hình mới ở trạng thái Tắt, xếp cuối. */
  public long add(String key, String name, String fileKey, String by) {
    return jdbc.queryForObject(
        """
        INSERT INTO stamp_icon (icon_key, name, file_url, enabled, sort_order, created_by)
        VALUES (?, ?, ?, FALSE, (SELECT COALESCE(max(sort_order), 0) + 1 FROM stamp_icon), ?)
        RETURNING id
        """,
        Long.class,
        key,
        name,
        fileKey,
        by);
  }

  public void rename(long id, String name, String by) {
    jdbc.update(
        "UPDATE stamp_icon SET name = ?, updated_at = now(), updated_by = ? WHERE id = ?",
        name,
        by,
        id);
  }

  public void setEnabled(long id, boolean enabled, String by) {
    jdbc.update(
        "UPDATE stamp_icon SET enabled = ?, updated_at = now(), updated_by = ? WHERE id = ?",
        enabled,
        by,
        id);
  }

  private static IconRecord icon(ResultSet rs, int row) throws SQLException {
    return new IconRecord(
        rs.getLong("id"),
        rs.getString("icon_key"),
        rs.getString("name"),
        rs.getString("file_url"),
        rs.getBoolean("enabled"),
        rs.getInt("missions"),
        rs.getTimestamp("created_at").toInstant());
  }
}
