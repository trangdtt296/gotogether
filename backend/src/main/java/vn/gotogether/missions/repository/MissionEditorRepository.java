package vn.gotogether.missions.repository;

import java.math.BigDecimal;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.Instant;
import java.util.HashMap;
import java.util.Map;
import java.util.Optional;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Repository;

/** Đọc, tạo, sửa một nhiệm vụ (ADM-04). Trạng thái hiển thị suy từ lịch tuần như ADM-03. */
@Repository
@RequiredArgsConstructor
public class MissionEditorRepository {

  /** Một dòng nhiệm vụ như lưu trong DB, kèm trạng thái hiển thị. */
  public record Row(
      long id,
      String code,
      String title,
      String description,
      long cityId,
      String cityName,
      String type,
      BigDecimal latitude,
      BigDecimal longitude,
      Integer radiusM,
      String address,
      String difficulty,
      Long stampIconId,
      String source,
      String proposerName,
      String displayStatus,
      long releaseCount,
      Instant updatedAt) {}

  /** Giá trị ghi xuống DB. */
  public record Values(
      String title,
      String description,
      long cityId,
      String type,
      BigDecimal latitude,
      BigDecimal longitude,
      Integer radiusM,
      String address,
      String difficulty,
      Long stampIconId,
      String status) {}

  private static final String SELECT =
      """
      SELECT m.id, m.code, m.title, m.description, m.city_id, c.name AS city_name,
             m.mission_type, m.latitude, m.longitude, m.radius_m, m.address, m.difficulty,
             m.stamp_icon_id, m.source,
             CASE WHEN m.show_proposer_name THEN u.display_name END AS proposer_name,
             CASE
               WHEN COALESCE(s.upcoming, 0) > 0 THEN 'SCHEDULED'
               WHEN COALESCE(s.released, 0) > 0 THEN 'PUBLISHED'
               ELSE m.status
             END AS display_status,
             COALESCE(s.released, 0) AS release_count,
             COALESCE(m.updated_at, m.created_at) AS changed_at
      FROM mission m
      JOIN city c ON c.id = m.city_id
      LEFT JOIN mission_proposal p ON p.id = m.proposal_id
      LEFT JOIN app_user u ON u.id = p.user_id
      LEFT JOIN (
        SELECT ms.mission_id,
               COUNT(*) FILTER (WHERE w.start_at > :now OR se.published_at IS NULL) AS upcoming,
               COUNT(*) FILTER (WHERE w.start_at <= :now AND se.published_at IS NOT NULL) AS released
        FROM mission_schedule ms
        JOIN season_week w ON w.id = ms.season_week_id
        JOIN season se ON se.id = w.season_id
        GROUP BY ms.mission_id
      ) s ON s.mission_id = m.id
      WHERE m.deleted = FALSE AND m.id = :id
      """;

  private final JdbcClient jdbc;

  public Optional<Row> find(long id, Instant now) {
    return jdbc.sql(SELECT)
        .param("id", id)
        .param("now", Timestamp.from(now))
        .query(MissionEditorRepository::map)
        .optional();
  }

  /** Mã mới dạng {@code NV-0001} (cùng dãy số với bản nhân bản ở ADM-03). */
  public long insert(Values v, String actorId, Instant now) {
    return jdbc.sql(
            """
            INSERT INTO mission (code, city_id, title, description, mission_type, latitude,
                longitude, radius_m, address, difficulty, stamp_icon_id,
                source, status, created_at, created_by)
            SELECT 'NV-' || LPAD(n::text, GREATEST(4, LENGTH(n::text)), '0'), :cityId, :title,
                :description, :type, :latitude, :longitude, :radiusM, :address, :difficulty,
                CAST(:stampIconId AS BIGINT), 'INTERNAL', :status, :now, :actorId
            FROM nextval('mission_code_seq') AS n
            RETURNING id
            """)
        .params(bind(v, actorId, now))
        .query(Long.class)
        .single();
  }

  /** ADM-07: nhãn nguồn "Đề xuất" ở Web admin, không ghi tên người đề xuất. */
  public void linkProposal(long missionId, long proposalId) {
    jdbc.sql(
            "UPDATE mission SET source = 'PROPOSAL', proposal_id = :proposalId,"
                + " show_proposer_name = FALSE WHERE id = :id")
        .param("proposalId", proposalId)
        .param("id", missionId)
        .update();
  }

  public void update(long id, Values v, String actorId, Instant now) {
    jdbc.sql(
            """
            UPDATE mission SET city_id = :cityId, title = :title, description = :description,
                mission_type = :type, latitude = :latitude, longitude = :longitude,
                radius_m = :radiusM, address = :address, difficulty = :difficulty,
                stamp_icon_id = :stampIconId,
                status = :status,
                updated_at = :now, updated_by = :actorId
            WHERE id = :id
            """)
        .params(withId(bind(v, actorId, now), id))
        .update();
  }

  private static Map<String, Object> withId(Map<String, Object> values, long id) {
    values.put("id", id);
    return values;
  }

  private static Map<String, Object> bind(Values v, String actorId, Instant now) {
    Map<String, Object> values = new HashMap<>();
    values.put("cityId", v.cityId());
    values.put("title", v.title());
    values.put("description", v.description());
    values.put("type", v.type());
    values.put("latitude", v.latitude());
    values.put("longitude", v.longitude());
    values.put("radiusM", v.radiusM());
    values.put("address", v.address());
    values.put("difficulty", v.difficulty());
    values.put("stampIconId", v.stampIconId());
    values.put("status", v.status());
    values.put("actorId", actorId);
    values.put("now", Timestamp.from(now));
    return values;
  }

  private static Row map(ResultSet rs, int row) throws SQLException {
    Timestamp changed = rs.getTimestamp("changed_at");
    return new Row(
        rs.getLong("id"),
        rs.getString("code"),
        rs.getString("title"),
        rs.getString("description"),
        rs.getLong("city_id"),
        rs.getString("city_name"),
        rs.getString("mission_type"),
        rs.getBigDecimal("latitude"),
        rs.getBigDecimal("longitude"),
        (Integer) rs.getObject("radius_m"),
        rs.getString("address"),
        rs.getString("difficulty"),
        (Long) rs.getObject("stamp_icon_id"),
        rs.getString("source"),
        rs.getString("proposer_name"),
        rs.getString("display_status"),
        rs.getLong("release_count"),
        changed == null ? null : changed.toInstant());
  }
}
