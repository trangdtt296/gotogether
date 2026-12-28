package vn.gotogether.missions.repository;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.text.Normalizer;
import java.time.Instant;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Repository;
import vn.gotogether.missions.dto.request.MissionFilter;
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
      SELECT m.id, m.code, m.title, m.city_id, c.name AS city_name, m.address, m.mission_type, m.difficulty,
             m.source,
             CASE WHEN m.show_proposer_name THEN u.display_name END AS proposer_name,
             CASE
               WHEN COALESCE(s.upcoming, 0) > 0 THEN 'SCHEDULED'
               WHEN COALESCE(s.released, 0) > 0 THEN 'PUBLISHED'
               ELSE m.status
             END AS display_status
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
      WHERE m.deleted = FALSE
      """;

  /** Cột được sắp xếp (tên tham số {@code sort} → biểu thức SQL); giá trị khác bỏ qua. */
  private static final Map<String, String> SORT_COLUMNS =
      Map.of(
          "code", "r.code",
          "title", "r.title COLLATE \"vi-x-icu\"",
          "city", "r.city_name COLLATE \"vi-x-icu\"",
          "address", "r.address COLLATE \"vi-x-icu\"",
          "type", "r.mission_type",
          "difficulty", "array_position(ARRAY['EASY','MEDIUM','HARD'], r.difficulty::text)",
          "source", "r.source",
          "status",
              "array_position(ARRAY['DRAFT','READY','SCHEDULED','PUBLISHED'],"
                  + " r.display_status::text)");

  private final JdbcClient jdbc;

  /** Một trang; không chọn cột sắp xếp thì nhiệm vụ mới tạo trên cùng. */
  public List<AdminMissionResponse> search(
      MissionFilter filter, String sort, Instant now, int limit, long offset) {
    Map<String, Object> params = new HashMap<>();
    String sql = "SELECT * FROM (" + ROWS + ") r " + where(filter, params) + orderBy(sort);
    params.put("now", Timestamp.from(now));
    params.put("limit", limit);
    params.put("offset", offset);
    return jdbc.sql(sql + " LIMIT :limit OFFSET :offset")
        .params(params)
        .query(MissionLibraryRepository::map)
        .list();
  }

  public long count(MissionFilter filter, Instant now) {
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

  /** Số tuần của ô lịch đang giữ nhiệm vụ, kể cả tuần đã qua và mùa Nháp (V-01). */
  public Optional<Integer> scheduledWeek(long missionId) {
    return jdbc.sql(
            """
            SELECT w.week_no FROM mission_schedule ms
            JOIN season_week w ON w.id = ms.season_week_id
            WHERE ms.mission_id = :id
            """)
        .param("id", missionId)
        .query(Integer.class)
        .optional();
  }

  /** Khóa chung với lưu lịch (ADM-05): không xóa đúng lúc nhiệm vụ đang được xếp. */
  public void lockSchedule() {
    jdbc.sql("SELECT pg_advisory_xact_lock(hashtext('mission_schedule'))").query().singleRow();
  }

  /**
   * A1, BR-01: bản Nháp mới ở thành phố đích (kể cả chính thành phố hiện tại), mã mới, cùng nội
   * dung, hình tem đã tắt thì bỏ (ADM-20 BR-07). Khác thành phố thì địa điểm để trống; cùng thành
   * phố thì giữ địa điểm. Tài trợ không chép (phát triển sau, quyết định ngày 04/12/2026).
   *
   * @return id bản mới
   */
  public long insertClone(long sourceId, long cityId, String actorId, Instant now) {
    return jdbc.sql(
            """
            INSERT INTO mission (code, city_id, title, description, mission_type, radius_m,
                difficulty, source, proposal_id, show_proposer_name, cloned_from_id, status,
                latitude, longitude, address, stamp_icon_id, created_at, created_by)
            SELECT 'NV-' || LPAD(n::text, GREATEST(4, LENGTH(n::text)), '0'), :cityId, title,
                description, mission_type, radius_m, difficulty, source, proposal_id, show_proposer_name,
                id, 'DRAFT',
                CASE WHEN city_id = :cityId THEN latitude END,
                CASE WHEN city_id = :cityId THEN longitude END,
                CASE WHEN city_id = :cityId THEN address END,
                (SELECT i.id FROM stamp_icon i WHERE i.id = mission.stamp_icon_id AND i.enabled),
                :now, :actorId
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

  public void delete(long id, String actorId, Instant now) {
    jdbc.sql(
            "UPDATE mission SET deleted = TRUE, updated_at = :now, updated_by = :actorId"
                + " WHERE id = :id")
        .param("id", id)
        .param("actorId", actorId)
        .param("now", Timestamp.from(now))
        .update();
  }

  /** {@code sort} dạng {@code cột,asc|desc}. */
  private static String orderBy(String sort) {
    String[] parts = sort == null ? new String[0] : sort.split(",", 2);
    String column = parts.length == 0 ? null : SORT_COLUMNS.get(parts[0]);
    if (column == null) {
      return " ORDER BY r.id DESC";
    }
    String direction = parts.length > 1 && "desc".equalsIgnoreCase(parts[1]) ? " DESC" : " ASC";
    return " ORDER BY " + column + direction + ", r.id DESC";
  }

  private static String where(MissionFilter f, Map<String, Object> params) {
    StringBuilder sql = new StringBuilder("WHERE TRUE");
    if (f.keyword() != null) {
      sql.append(
          " AND (unaccent(r.title) ILIKE unaccent(:keyword) OR unaccent(r.code) ILIKE"
              + " unaccent(:keyword) OR unaccent(COALESCE(r.address, '')) ILIKE unaccent(:keyword))");
      // Không phân biệt hoa thường và dấu: "an pho" tìm được "Ăn phở"
      String escaped =
          Normalizer.normalize(f.keyword(), Normalizer.Form.NFC)
              .replace("\\", "\\\\")
              .replace("%", "\\%")
              .replace("_", "\\_");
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
        rs.getString("address"),
        rs.getString("mission_type"),
        rs.getString("difficulty"),
        rs.getString("source"),
        rs.getString("proposer_name"),
        rs.getString("display_status"),
        0);
  }
}
