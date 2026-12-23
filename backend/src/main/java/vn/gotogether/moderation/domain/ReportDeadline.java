package vn.gotogether.moderation.domain;

import java.time.DayOfWeek;
import java.time.Duration;
import java.time.Instant;
import java.time.ZoneId;
import java.time.ZonedDateTime;

/**
 * Hạn xử lý báo cáo (ADM-15 BR-04): an toàn 24 giờ, danh mục khác 3 ngày làm việc, yêu cầu gỡ ảnh 7
 * ngày làm việc. Ngày làm việc là Thứ Hai tới Thứ Sáu, chưa trừ ngày lễ.
 */
public final class ReportDeadline {

  private static final ZoneId VIETNAM = ZoneId.of("Asia/Ho_Chi_Minh");
  private static final Duration SAFETY = Duration.ofHours(24);
  private static final int WORKING_DAYS = 3;
  private static final int PHOTO_REMOVAL_WORKING_DAYS = 7;

  private ReportDeadline() {}

  public static Instant of(ReportCategory category, Instant submittedAt) {
    return category == ReportCategory.SAFETY
        ? submittedAt.plus(SAFETY)
        : plusWorkingDays(submittedAt, WORKING_DAYS);
  }

  /** Yêu cầu gỡ ảnh có mặt mình (NFR-06). */
  public static Instant ofPhotoRemoval(Instant submittedAt) {
    return plusWorkingDays(submittedAt, PHOTO_REMOVAL_WORKING_DAYS);
  }

  private static Instant plusWorkingDays(Instant from, int days) {
    ZonedDateTime due = from.atZone(VIETNAM);
    int left = days;
    while (left > 0) {
      due = due.plusDays(1);
      if (due.getDayOfWeek() != DayOfWeek.SATURDAY && due.getDayOfWeek() != DayOfWeek.SUNDAY) {
        left--;
      }
    }
    return due.toInstant();
  }
}
