package vn.gotogether.auth.service.admin;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.Clock;
import java.time.LocalDate;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.auth.dto.response.AuditLogFiltersResponse;
import vn.gotogether.auth.dto.response.AuditLogResponse;
import vn.gotogether.shared.audit.AdminAuditLogger;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.shared.web.PageResponse;

/**
 * ADM-25 Nhật ký quản trị: chỉ đọc (BR-01), lọc và xuất CSV. Dùng SQL trực tiếp vì cần tên đối
 * tượng từ nhiều bảng.
 */
@Service
@RequiredArgsConstructor
public class AuditLogService {

  static final String ACTION_EXPORT = "AUDIT_LOG_EXPORT";
  static final int EXPORT_MAX_ROWS = 50_000;
  private static final int PAGE_SIZE_MAX = 100;

  /** QĐ-50: ngày lọc tính theo giờ Việt Nam. */
  private static final ZoneId ZONE = ZoneId.of("Asia/Ho_Chi_Minh");

  private static final DateTimeFormatter CSV_TIME =
      DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm:ss").withZone(ZONE);

  private static final String SELECT =
      """
      SELECT l.id, l.occurred_at, COALESCE(a.email, l.actor_id) AS actor, l.actor_role,
             l.ip_address, l.action, l.target_type, l.target_id, l.reason,
             l.before_value #>> '{}' AS old_value, l.after_value #>> '{}' AS new_value,
             CASE l.target_type
               WHEN 'SYSTEM_PARAMETER' THEN
                 (SELECT p.description FROM system_parameter p WHERE p.param_key = l.target_id)
               WHEN 'CITY' THEN (SELECT c.name FROM city c WHERE c.id::text = l.target_id)
               WHEN 'MISSION' THEN
                 (SELECT m.code || ' – ' || m.title FROM mission m WHERE m.id::text = l.target_id)
               WHEN 'SEASON' THEN (SELECT s.name || ' (' || c.name || ')' FROM season s
                       JOIN city c ON c.id = s.city_id WHERE s.id::text = l.target_id)
               WHEN 'LEGAL_DOCUMENT_VERSION' THEN
                 (SELECT CASE d.doc_type
                           WHEN 'SENSITIVE_DATA' THEN 'Chính sách dữ liệu nhạy cảm'
                           ELSE 'Điều khoản và quyền riêng tư'
                         END || ' ' || d.version_no || '.' || d.version_minor
                    FROM legal_document_version d WHERE d.id::text = l.target_id)
               WHEN 'APP_USER' THEN
                 (SELECT '@' || u.username FROM app_user u WHERE u.id::text = l.target_id)
               WHEN 'POSTER_TEMPLATE' THEN
                 (SELECT p.name FROM poster_template p WHERE p.id::text = l.target_id)
               WHEN 'STAMP_ICON' THEN
                 (SELECT i.name FROM stamp_icon i WHERE i.id::text = l.target_id)
               WHEN 'BADGE' THEN (SELECT b.name FROM badge b WHERE b.id::text = l.target_id)
               WHEN 'NOTIFICATION_CAMPAIGN' THEN
                 (SELECT k.title FROM notification_campaign k WHERE k.id::text = l.target_id)
               WHEN 'ADMIN_ACCOUNT' THEN
                 (SELECT t.email FROM admin_account t WHERE t.id::text = l.target_id)
             END AS target_name
        FROM admin_audit_log l
        LEFT JOIN admin_account a ON a.id::text = l.actor_id
      """;

  private final JdbcTemplate jdbc;
  private final AdminAuditLogger audit;
  private final Clock clock;

  /** Bộ lọc của luồng chính bước 2; ô trống là {@code null}. */
  public record Filter(
      LocalDate from,
      LocalDate to,
      String actorId,
      String role,
      String action,
      String targetType,
      String targetId) {}

  private record Where(String sql, List<Object> args) {}

  @Transactional(readOnly = true)
  public PageResponse<AuditLogResponse> search(Filter filter, int page, int size) {
    int pageSize = Math.clamp(size, 1, PAGE_SIZE_MAX);
    int pageNo = Math.max(page, 1);
    Where where = where(filter);
    long total =
        jdbc.queryForObject(
            "SELECT count(*) FROM admin_audit_log l" + where.sql(),
            Long.class,
            where.args().toArray());
    List<Object> args = new ArrayList<>(where.args());
    args.add(pageSize);
    args.add((long) (pageNo - 1) * pageSize);
    List<AuditLogResponse> items =
        jdbc.query(
            SELECT + where.sql() + " ORDER BY l.occurred_at DESC, l.id DESC LIMIT ? OFFSET ?",
            (rs, i) -> toRow(rs),
            args.toArray());
    return new PageResponse<>(
        items, pageNo, pageSize, total, (int) Math.ceil((double) total / pageSize));
  }

  @Transactional(readOnly = true)
  public AuditLogFiltersResponse filters() {
    return new AuditLogFiltersResponse(
        jdbc.query(
            """
            SELECT a.id::text AS id, a.email FROM admin_account a
             WHERE EXISTS (SELECT 1 FROM admin_audit_log l WHERE l.actor_id = a.id::text)
             ORDER BY a.email
            """,
            (rs, i) ->
                new AuditLogFiltersResponse.Account(rs.getString("id"), rs.getString("email"))),
        distinct("action"),
        distinct("target_type"));
  }

  /** A2: xuất các dòng đang lọc, tối đa 50.000 dòng; việc xuất cũng ghi nhật ký (BR-02). */
  @Transactional
  public String export(Filter filter, String actorId, String actorRole, String ipAddress) {
    Where where = where(filter);
    List<AuditLogResponse> rows =
        jdbc.query(
            SELECT
                + where.sql()
                + " ORDER BY l.occurred_at DESC, l.id DESC LIMIT "
                + EXPORT_MAX_ROWS,
            (rs, i) -> toRow(rs),
            where.args().toArray());
    // BOM để Excel đọc đúng tiếng Việt
    StringBuilder csv =
        new StringBuilder("\uFEFFThời gian,Tài khoản,Vai trò,IP,Thao tác,Loại đối tượng,")
            .append("Mã đối tượng,Tên đối tượng,Giá trị cũ,Giá trị mới,Lý do\r\n");
    for (AuditLogResponse r : rows) {
      appendLine(
          csv,
          CSV_TIME.format(r.occurredAt()),
          r.actor(),
          AuditLogLabels.role(r.actorRole()),
          r.ipAddress(),
          AuditLogLabels.action(r.action()),
          AuditLogLabels.targetType(r.targetType()),
          r.targetId(),
          r.targetName(),
          r.oldValue(),
          r.newValue(),
          r.reason());
    }
    audit.log(
        actorId, actorRole, ipAddress, ACTION_EXPORT, "AUDIT_LOG", null, rows.size() + " dòng");
    return csv.toString();
  }

  private static void appendLine(StringBuilder csv, String... cells) {
    for (int i = 0; i < cells.length; i++) {
      if (i > 0) {
        csv.append(',');
      }
      csv.append(cell(cells[i]));
    }
    csv.append("\r\n");
  }

  /** Bọc ngoặc kép; chặn ô bắt đầu bằng ký tự công thức khi mở bằng bảng tính. */
  static String cell(String value) {
    if (value == null) {
      return "";
    }
    String safe =
        !value.isEmpty() && "=+-@\t\r".indexOf(value.charAt(0)) >= 0 ? "'" + value : value;
    return '"' + safe.replace("\"", "\"\"") + '"';
  }

  /** V-01: mỗi lần lọc tối đa 1 năm; không chọn ngày thì lấy 1 năm gần nhất. */
  private Where where(Filter f) {
    LocalDate to = f.to() != null ? f.to() : LocalDate.now(clock.withZone(ZONE));
    LocalDate from = f.from() != null ? f.from() : to.minusYears(1);
    if (from.isBefore(to.minusYears(1))) {
      throw new BusinessException(MsgCode.MSG_A25_03, HttpStatus.UNPROCESSABLE_CONTENT);
    }
    StringBuilder sql = new StringBuilder(" WHERE l.occurred_at >= ? AND l.occurred_at < ?");
    List<Object> args = new ArrayList<>();
    args.add(Timestamp.from(from.atStartOfDay(ZONE).toInstant()));
    args.add(Timestamp.from(to.plusDays(1).atStartOfDay(ZONE).toInstant()));
    equalTo(sql, args, "l.actor_id", f.actorId());
    equalTo(sql, args, "l.actor_role", f.role());
    equalTo(sql, args, "l.action", f.action());
    equalTo(sql, args, "l.target_type", f.targetType());
    equalTo(sql, args, "l.target_id", f.targetId());
    return new Where(sql.toString(), args);
  }

  private static void equalTo(StringBuilder sql, List<Object> args, String column, String value) {
    if (value != null && !value.isBlank()) {
      sql.append(" AND ").append(column).append(" = ?");
      args.add(value.strip());
    }
  }

  private List<String> distinct(String column) {
    return jdbc.queryForList(
        "SELECT DISTINCT "
            + column
            + " FROM admin_audit_log WHERE "
            + column
            + " IS NOT NULL ORDER BY 1",
        String.class);
  }

  private static AuditLogResponse toRow(ResultSet rs) throws SQLException {
    return new AuditLogResponse(
        rs.getLong("id"),
        rs.getTimestamp("occurred_at").toInstant(),
        rs.getString("actor"),
        rs.getString("actor_role"),
        rs.getString("ip_address"),
        rs.getString("action"),
        rs.getString("target_type"),
        rs.getString("target_id"),
        rs.getString("target_name"),
        rs.getString("old_value"),
        rs.getString("new_value"),
        rs.getString("reason"));
  }
}
