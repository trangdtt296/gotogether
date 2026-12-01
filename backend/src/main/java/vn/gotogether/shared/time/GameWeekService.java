package vn.gotogether.shared.time;

import java.time.Clock;
import java.time.DayOfWeek;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
import java.time.ZonedDateTime;
import java.time.temporal.TemporalAdjusters;
import org.springframework.stereotype.Service;

/**
 * Tuần chơi theo giờ máy chủ (QĐ-50): từ 00:00:00 Thứ Hai đến 23:59:59 Chủ nhật.
 *
 * <p>Mọi chỗ cần "tuần này" dùng service này, không tự tính.
 */
@Service
public class GameWeekService {

  private final Clock clock;

  public GameWeekService(Clock clock) {
    this.clock = clock;
  }

  /** Khoảng thời gian của một tuần chơi; {@code end} là 23:59:59 Chủ nhật. */
  public record GameWeek(ZonedDateTime start, ZonedDateTime end) {

    public boolean contains(Instant instant) {
      return !instant.isBefore(start.toInstant()) && !instant.isAfter(end.toInstant());
    }
  }

  public GameWeek currentWeek() {
    return weekOf(Instant.now(clock));
  }

  public GameWeek weekOf(Instant instant) {
    ZoneId zone = clock.getZone();
    LocalDate monday =
        instant.atZone(zone).toLocalDate().with(TemporalAdjusters.previousOrSame(DayOfWeek.MONDAY));
    ZonedDateTime start = monday.atStartOfDay(zone);
    ZonedDateTime end = start.plusDays(7).minusSeconds(1);
    return new GameWeek(start, end);
  }
}
