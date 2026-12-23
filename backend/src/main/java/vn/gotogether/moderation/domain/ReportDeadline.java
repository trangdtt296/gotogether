package vn.gotogether.moderation.domain;

import java.time.DayOfWeek;
import java.time.Duration;
import java.time.Instant;
import java.time.ZoneId;
import java.time.ZonedDateTime;

/** Hạn xử lý báo cáo (ADM-15 BR-04): an toàn 24 giờ, danh mục khác 3 ngày làm việc. */
public final class ReportDeadline {

  private static final ZoneId VIETNAM = ZoneId.of("Asia/Ho_Chi_Minh");
  private static final Duration SAFETY = Duration.ofHours(24);
  private static final int WORKING_DAYS = 3;

  private ReportDeadline() {}

  /** Ngày làm việc là Thứ Hai tới Thứ Sáu, chưa trừ ngày lễ. */
  public static Instant of(ReportCategory category, Instant submittedAt) {
    if (category == ReportCategory.SAFETY) {
      return submittedAt.plus(SAFETY);
    }
    ZonedDateTime due = submittedAt.atZone(VIETNAM);
    int left = WORKING_DAYS;
    while (left > 0) {
      due = due.plusDays(1);
      if (due.getDayOfWeek() != DayOfWeek.SATURDAY && due.getDayOfWeek() != DayOfWeek.SUNDAY) {
        left--;
      }
    }
    return due.toInstant();
  }
}
