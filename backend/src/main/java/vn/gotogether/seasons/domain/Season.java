package vn.gotogether.seasons.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Table;
import java.time.Duration;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
import lombok.Getter;
import lombok.Setter;
import vn.gotogether.shared.persistence.BaseEntity;

/** Mùa chơi 4–52 tuần của một thành phố (bảng {@code season}, ADM-19; QĐ-74, QĐ-77). */
@Getter
@Setter
@Entity
@Table(name = "season")
public class Season extends BaseEntity {

  /** Chờ 1 ngày để xử lý báo cáo, hủy lượt check-in sai rồi mới chốt. */
  private static final Duration CLOSE_DELAY = Duration.ofDays(1);

  public static final int MIN_WEEKS = 4;
  public static final int MAX_WEEKS = 52;

  /** QĐ-77: mỗi thành phố có mùa riêng. */
  @Column(name = "city_id", nullable = false, updatable = false)
  private Long cityId;

  @Column(name = "name", nullable = false, length = 40)
  private String name;

  @Column(name = "start_date", nullable = false)
  private LocalDate startDate;

  @Column(name = "end_date", nullable = false)
  private LocalDate endDate;

  /** {@code null} khi còn Nháp. */
  @Column(name = "published_at")
  private Instant publishedAt;

  /** Đã hủy trước khi diễn ra: không còn tuần, không tính trùng thời gian. */
  @Column(name = "cancelled_at")
  private Instant cancelledAt;

  @Column(name = "finalized_at")
  private Instant finalizedAt;

  @Column(name = "finalized_by", length = 100)
  private String finalizedBy;

  @Column(name = "poster_opened_at")
  private Instant posterOpenedAt;

  @Column(name = "finalize_reminded_at")
  private Instant finalizeRemindedAt;

  /** BR-01, QĐ-75: ngày cuối của tuần cuối, mỗi tuần 7 ngày tính từ ngày bắt đầu. */
  public static LocalDate endDateOf(LocalDate startDate, int weeks) {
    return startDate.plusWeeks(weeks).minusDays(1);
  }

  public int weeks() {
    return (int) ((endDate.toEpochDay() - startDate.toEpochDay() + 1) / 7);
  }

  /** BR-01: 00:00:00 ngày bắt đầu. */
  public Instant startsAt(ZoneId zone) {
    return startDate.atStartOfDay(zone).toInstant();
  }

  /** Thời điểm ngay sau 23:59:59 ngày kết thúc. */
  public Instant endsAt(ZoneId zone) {
    return endDate.plusDays(1).atStartOfDay(zone).toInstant();
  }

  /** Số tuần ngắn nhất còn rút được: không bỏ tuần đã / đang chơi, không dưới 4 tuần. */
  public int shortestWeeksAt(Instant now, ZoneId zone) {
    long days = now.atZone(zone).toLocalDate().toEpochDay() - startDate.toEpochDay();
    return Math.max(MIN_WEEKS, (int) Math.floorDiv(days, 7) + 1);
  }

  /** Đã kết thúc đủ 1 ngày (BR-09 của APP-27) mà chưa chốt. Mùa Nháp, Đã hủy không chốt. */
  public boolean isDueToClose(Instant now, ZoneId zone) {
    return publishedAt != null
        && cancelledAt == null
        && finalizedAt == null
        && !now.isBefore(endsAt(zone).plus(CLOSE_DELAY));
  }

  public SeasonStatus statusAt(Instant now, ZoneId zone) {
    if (cancelledAt != null) {
      return SeasonStatus.CANCELLED;
    }
    if (publishedAt == null) {
      return SeasonStatus.DRAFT;
    }
    if (finalizedAt != null) {
      return SeasonStatus.ENDED;
    }
    if (now.isBefore(startsAt(zone))) {
      return SeasonStatus.UPCOMING;
    }
    return now.isBefore(endsAt(zone)) ? SeasonStatus.RUNNING : SeasonStatus.ENDED;
  }
}
