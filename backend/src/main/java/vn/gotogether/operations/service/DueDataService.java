package vn.gotogether.operations.service;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.Instant;
import java.util.Comparator;
import java.util.EnumMap;
import java.util.List;
import java.util.Map;
import javax.sql.DataSource;
import lombok.extern.slf4j.Slf4j;
import org.springframework.dao.DataAccessResourceFailureException;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import vn.gotogether.operations.dto.AdminTodoResponse;
import vn.gotogether.operations.dto.DueDataResponse;
import vn.gotogether.seasons.api.SeasonFinalizeApi;
import vn.gotogether.shared.audit.AdminAuditLogger;
import vn.gotogether.shared.maintenance.DueDataCleaner;
import vn.gotogether.shared.maintenance.DueDataKind;

/** ADM-22 “Dọn dữ liệu đến hạn” và ADM-02 “Việc cần làm” (QĐ-82). */
@Slf4j
@Service
public class DueDataService {

  static final String ACTION = "DATA_CLEANUP";

  /** Khóa phiên PostgreSQL (pg_try_advisory_lock), số tùy chọn riêng cho việc dọn dữ liệu. */
  private static final long LOCK_KEY = 820_222L;

  private final List<DueDataCleaner> cleaners;
  private final SeasonFinalizeApi seasons;
  private final DataSource dataSource;
  private final AdminAuditLogger audit;
  private final JdbcTemplate jdbc;

  /** Người bấm, ghi vào nhật ký quản trị (ADM-25). */
  public record Actor(String accountId, String role, String ipAddress) {}

  public DueDataService(
      List<DueDataCleaner> cleaners,
      SeasonFinalizeApi seasons,
      DataSource dataSource,
      AdminAuditLogger audit,
      JdbcTemplate jdbc) {
    // Tài khoản trước: xóa tài khoản dọn luôn phần dữ liệu của tài khoản đó
    this.cleaners = cleaners.stream().sorted(Comparator.comparing(DueDataCleaner::kind)).toList();
    this.seasons = seasons;
    this.dataSource = dataSource;
    this.audit = audit;
    this.jdbc = jdbc;
  }

  /** ADM-22 luồng chính bước 4: số lượng đến hạn, tính lúc mở khối. */
  public DueDataResponse due() {
    Map<DueDataKind, Long> counts = new EnumMap<>(DueDataKind.class);
    cleaners.forEach(c -> counts.merge(c.kind(), c.countDue(), Long::sum));
    return response(counts, lastRunAt());
  }

  /**
   * AC-02, BR-06, BR-07: dọn mọi loại đến hạn. Hai admin bấm cùng lúc thì chỉ một lần chạy, lần còn
   * lại trả về 0.
   */
  public DueDataResponse clean(Actor actor) {
    Map<DueDataKind, Long> done = new EnumMap<>(DueDataKind.class);
    withLock(
        () -> {
          cleaners.forEach(c -> done.merge(c.kind(), c.cleanDue(), Long::sum));
          DueDataResponse r = response(done, null);
          // BR-07: chỉ ghi số lượng, không ghi thông tin cá nhân
          audit.log(
              actor.accountId(),
              actor.role(),
              actor.ipAddress(),
              ACTION,
              "SYSTEM",
              null,
              "Tài khoản: %d, nhật ký: %d, tọa độ: %d, thông báo: %d"
                  .formatted(r.accounts(), r.logs(), r.checkinLocations(), r.notifications()));
        });
    return response(done, lastRunAt());
  }

  /** ADM-02 BR-06. */
  public AdminTodoResponse todo() {
    DueDataResponse d = due();
    return new AdminTodoResponse(
        seasons.countDueToFinalize(),
        d.accounts(),
        d.logs() + d.checkinLocations() + d.notifications() > 0);
  }

  /**
   * Giữ khóa trên một kết nối riêng (không dùng kết nối của giao dịch đang chạy) suốt lúc dọn;
   * không lấy được khóa thì bỏ qua. Kết nối đóng thì khóa tự nhả.
   */
  private void withLock(Runnable task) {
    try (Connection c = dataSource.getConnection()) {
      if (!lock(c, "SELECT pg_try_advisory_lock(?)")) {
        log.info("Đang có người dọn dữ liệu, bỏ qua lần bấm này");
        return;
      }
      try {
        task.run();
      } finally {
        lock(c, "SELECT pg_advisory_unlock(?)");
      }
    } catch (SQLException e) {
      throw new DataAccessResourceFailureException("Không lấy được khóa dọn dữ liệu", e);
    }
  }

  private static boolean lock(Connection c, String sql) throws SQLException {
    try (PreparedStatement ps = c.prepareStatement(sql)) {
      ps.setLong(1, LOCK_KEY);
      try (ResultSet rs = ps.executeQuery()) {
        return rs.next() && rs.getBoolean(1);
      }
    }
  }

  private Instant lastRunAt() {
    Timestamp at =
        jdbc.queryForObject(
            "SELECT max(occurred_at) FROM admin_audit_log WHERE action = ?",
            Timestamp.class,
            ACTION);
    return at == null ? null : at.toInstant();
  }

  private static DueDataResponse response(Map<DueDataKind, Long> counts, Instant lastRunAt) {
    return new DueDataResponse(
        counts.getOrDefault(DueDataKind.ACCOUNTS, 0L),
        counts.getOrDefault(DueDataKind.LOGS, 0L),
        counts.getOrDefault(DueDataKind.CHECKIN_LOCATIONS, 0L),
        counts.getOrDefault(DueDataKind.NOTIFICATIONS, 0L),
        lastRunAt);
  }
}
