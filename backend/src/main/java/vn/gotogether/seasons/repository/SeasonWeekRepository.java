package vn.gotogether.seasons.repository;

import java.sql.Timestamp;
import java.time.ZoneId;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;
import vn.gotogether.seasons.domain.Season;

/** Bảng {@code season_week} và các ràng buộc quanh mùa. */
@Repository
@RequiredArgsConstructor
public class SeasonWeekRepository {

  private final JdbcTemplate jdbc;

  /**
   * QĐ-75: mỗi tuần 7 ngày tính từ ngày bắt đầu mùa, từ 00:00:00 tới 23:59:59. Tuần đã có thì chỉ
   * dời ngày, giữ nguyên lịch nhiệm vụ đã xếp (sửa mùa Nháp).
   */
  public void createWeeks(Season season, ZoneId zone) {
    for (int week = 1; week <= season.weeks(); week++) {
      var start = season.getStartDate().plusWeeks(week - 1L).atStartOfDay(zone);
      jdbc.update(
          "INSERT INTO season_week (season_id, week_no, start_at, end_at) VALUES (?, ?, ?, ?)"
              + " ON CONFLICT (season_id, week_no)"
              + " DO UPDATE SET start_at = EXCLUDED.start_at, end_at = EXCLUDED.end_at",
          season.getId(),
          week,
          Timestamp.from(start.toInstant()),
          Timestamp.from(start.plusWeeks(1).minusSeconds(1).toInstant()));
    }
  }

  public void deleteWeeks(long seasonId) {
    jdbc.update("DELETE FROM season_week WHERE season_id = ?", seasonId);
  }

  /** Bỏ các tuần cuối chưa tới, kèm lịch nhiệm vụ đã xếp cho các tuần đó. */
  public int deleteWeeksAfter(long seasonId, int weekNo) {
    int schedules =
        jdbc.update(
            """
            DELETE FROM mission_schedule WHERE season_week_id IN
                (SELECT id FROM season_week WHERE season_id = ? AND week_no > ?)
            """,
            seasonId,
            weekNo);
    jdbc.update("DELETE FROM season_week WHERE season_id = ? AND week_no > ?", seasonId, weekNo);
    return schedules;
  }

  /** Số ô đã xếp nhiệm vụ của mùa, để báo trước khi hủy mùa. */
  public int countSchedules(long seasonId) {
    return jdbc.queryForObject(
        "SELECT count(*) FROM mission_schedule s JOIN season_week w ON w.id = s.season_week_id"
            + " WHERE w.season_id = ?",
        Integer.class,
        seasonId);
  }

  /** Mùa đã xếp lịch nhiệm vụ (ADM-05) thì không đổi ngày, không xóa. */
  public boolean hasSchedule(long seasonId) {
    return Boolean.TRUE.equals(
        jdbc.queryForObject(
            "SELECT EXISTS (SELECT 1 FROM mission_schedule WHERE season_id = ?)",
            Boolean.class,
            seasonId));
  }

  /** Khóa trong giao dịch để 2 lần lưu cùng lúc không tạo ra mùa chồng lấn (V-01). */
  public void lockCalendar() {
    jdbc.execute("SELECT pg_advisory_xact_lock(hashtext('season_calendar'))");
  }
}
