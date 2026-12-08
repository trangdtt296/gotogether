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

  /** QĐ-50: mỗi tuần từ 00:00:00 Thứ Hai tới 23:59:59 Chủ nhật. */
  public void createWeeks(Season season, ZoneId zone) {
    for (int week = 1; week <= season.weeks(); week++) {
      var start = season.getStartDate().plusWeeks(week - 1L).atStartOfDay(zone);
      jdbc.update(
          "INSERT INTO season_week (season_id, week_no, start_at, end_at) VALUES (?, ?, ?, ?)",
          season.getId(),
          week,
          Timestamp.from(start.toInstant()),
          Timestamp.from(start.plusWeeks(1).minusSeconds(1).toInstant()));
    }
  }

  public void deleteWeeks(long seasonId) {
    jdbc.update("DELETE FROM season_week WHERE season_id = ?", seasonId);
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
