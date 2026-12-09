package vn.gotogether.missions.repository;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.Instant;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Repository;
import vn.gotogether.missions.dto.response.AdminMissionResponse;

/**
 * Truy vấn Kho nhiệm vụ (ADM-03). Trạng thái "Đã lên lịch" / "Đã phát hành" suy từ lịch tuần
 * (mission_schedule, season_week), không lưu ở cột {@code mission.status}.
 */
@Repository
@RequiredArgsConstructor
public class MissionLibraryRepository {

  private static final String ROWS =
      """
      SELECT m.id, m.code, m.title, m.city_id, c.name AS city_name, m.mission_type, m.difficulty,
             m.source,
             CASE WHEN m.show_proposer_name THEN u.display_name END AS proposer_name,
             CASE
               WHEN m.status = 'ARCHIVED' THEN 'ARCHIVED'
               WHEN COALESCE(s.upcoming, 0) > 0 THEN 'SCHEDULED'
               WHEN COALESCE(s.released, 0) > 0 THEN 'PUBLISHED'
               ELSE m.status
             END AS display_status,
             COALESCE(s.released, 0) AS release_count
      FROM mission m
      JOIN city c ON c.id = m.city_id
      LEFT JOIN mission_proposal p ON p.id = m.proposal_id
      LEFT JOIN app_user u ON u.id = p.user_id
      LEFT JOIN (
        SELECT ms.mission_id,
               COUNT(*) FILTER (WHERE w.start_at > :now) AS upcoming,
               COUNT(*) FILTER (WHERE w.start_at <= :now) AS released
        FROM mission_schedule ms
        JOIN season_week w ON w.id = ms.season_week_id
        GROUP BY ms.mission_id
      ) s ON s.mission_id = m.id
      WHERE m.deleted = FALSE
      """;

  private final JdbcClient jdbc;

  /** Bộ lọc của bảng; giá trị {@code null} là không lọc. */
  public record Filter(
      String keyword, Long cityId, String type, String difficulty, String source, String status) {}

  /** Một trang, nhiệm vụ mới tạo trên cùng. */
  public List<AdminMissionResponse> search(Filter filter, Instant now, int limit, long offset) {
    Map<String, Object> params = new HashMap<>();
    String sql = "SELECT * FROM (" + ROWS + ") r " + where(filter, params) + " ORDER BY r.id DESC";
    params.put("now", Timestamp.from(now));
    params.put("limit", limit);
    params.put("offset", offset);
    return jdbc.sql(sql + " LIMIT :limit OFFSET :offset")
        .params(params)
        .query(MissionLibraryRepository::map)
        .list();
  }

  public long count(Filter filter, Instant now) {
    Map<String, Object> params = new HashMap<>();
    String sql = "SELECT COUNT(*) FROM (" + ROWS + ") r " + where(filter, params);
    params.put("now", Timestamp.from(now));
    return jdbc.sql(sql).params(params).query(Long.class).single();
  }

  public Optional<AdminMissionResponse> find(long id, Instant now) {
    return jdbc.sql("SELECT * FROM (" + ROWS + ") r WHERE r.id = :id")
        .param("now", Timestamp.from(now))
        .param("id", id)
        .query(MissionLibraryRepository::map)
        .optional();
  }

  /** Số thứ tự trong mùa của tuần chưa phát hành gần nhất đang xếp nhiệm vụ này (V-01). */
  public Optional<Integer> nextScheduledWeek(long missionId, Instant now) {
    return jdbc.sql(
            """
            SELECT w.week_no FROM mission_schedule ms
            JOIN season_week w ON w.id = ms.season_week_id
            WHERE ms.mission_id = :id AND w.start_at > :now
            ORDER BY w.start_at LIMIT 1
            """)
        .param("id", missionId)
        .param("now", Timestamp.from(now))
        .query(Integer.class)
        .optional();
  }

  /**
   * A1, BR-01: bản Nháp mới ở thành phố đích, mã mới, cùng nội dung. Địa điểm để trống. Tài trợ
   * không chép (phát triển sau, quyết định ngày 04/12/2026).
   *
   * @return id bản mới
   */
  public long insertClone(long sourceId, long cityId, String actorId, Instant now) {
    return jdbc.sql(
            """
            INSERT INTO mission (code, city_id, title, description, mission_type, radius_m,
                difficulty, has_unverifiable_rule, unverifiable_note, cost_range, image_url,
                source, proposal_id, show_proposer_name, cloned_from_id, status,
                created_at, created_by)
            SELECT 'NV-' || LPAD(n::text, GREATEST(4, LENGTH(n::text)), '0'), :cityId, title,
                description, mission_type, radius_m, difficulty, has_unverifiable_rule,
                unverifiable_note, cost_range, image_url, source, proposal_id, show_proposer_name,
                id, 'DRAFT', :now, :actorId
            FROM mission, nextval('mission_code_seq') AS n
            WHERE id = :sourceId
            RETURNING id
            """)
        .param("sourceId", sourceId)
        .param("cityId", cityId)
        .param("actorId", actorId)
        .param("now", Timestamp.from(now))
        .query(Long.class)
        .single();
  }

  public void archive(long id, String actorId, Instant now) {
    jdbc.sql(
            "UPDATE mission SET status = 'ARCHIVED', updated_at = :now, updated_by = :actorId"
                + " WHERE id = :id")
        .param("id", id)
        .param("actorId", actorId)
        .param("now", Timestamp.from(now))
        .update();
  }

  private static String where(Filter f, Map<String, Object> params) {
    StringBuilder sql = new StringBuilder("WHERE TRUE");
    if (f.keyword() != null) {
      sql.append(" AND (r.title ILIKE :keyword OR r.code ILIKE :keyword)");
      String escaped = f.keyword().replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_");
      params.put("keyword", "%" + escaped + "%");
    }
    equal(sql, params, "city_id", "cityId", f.cityId());
    equal(sql, params, "mission_type", "type", f.type());
    equal(sql, params, "difficulty", "difficulty", f.difficulty());
    equal(sql, params, "source", "source", f.source());
    equal(sql, params, "display_status", "status", f.status());
    return sql.toString();
  }

  private static void equal(
      StringBuilder sql, Map<String, Object> params, String column, String name, Object value) {
    if (value != null) {
      sql.append(" AND r.").append(column).append(" = :").append(name);
      params.put(name, value);
    }
  }

  private static AdminMissionResponse map(ResultSet rs, int row) throws SQLException {
    return new AdminMissionResponse(
        rs.getLong("id"),
        rs.getString("code"),
        rs.getString("title"),
        rs.getLong("city_id"),
        rs.getString("city_name"),
        rs.getString("mission_type"),
        rs.getString("difficulty"),
        rs.getString("source"),
        rs.getString("proposer_name"),
        rs.getString("display_status"),
        rs.getLong("release_count"),
        0);
  }
}
