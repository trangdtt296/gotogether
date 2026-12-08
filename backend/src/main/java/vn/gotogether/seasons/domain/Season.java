package vn.gotogether.seasons.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Table;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
import lombok.Getter;
import lombok.Setter;
import vn.gotogether.shared.persistence.BaseEntity;

/** Mùa chơi 12 tuần (bảng {@code season}, ADM-19, QĐ-56). */
@Getter
@Setter
@Entity
@Table(name = "season")
public class Season extends BaseEntity {

  public static final int WEEKS = 12;

  @Column(name = "name", nullable = false, length = 40)
  private String name;

  @Column(name = "start_date", nullable = false)
  private LocalDate startDate;

  @Column(name = "end_date", nullable = false)
  private LocalDate endDate;

  @Column(name = "finalized_at")
  private Instant finalizedAt;

  @Column(name = "finalized_by", length = 100)
  private String finalizedBy;

  @Column(name = "poster_opened_at")
  private Instant posterOpenedAt;

  @Column(name = "finalize_reminded_at")
  private Instant finalizeRemindedAt;

  /** BR-01: Chủ nhật tuần 12. */
  public static LocalDate endDateOf(LocalDate startDate) {
    return startDate.plusWeeks(WEEKS).minusDays(1);
  }

  /** BR-01: 00:00:00 Thứ Hai. */
  public Instant startsAt(ZoneId zone) {
    return startDate.atStartOfDay(zone).toInstant();
  }

  /** Thời điểm ngay sau 23:59:59 Chủ nhật tuần 12. */
  public Instant endsAt(ZoneId zone) {
    return endDate.plusDays(1).atStartOfDay(zone).toInstant();
  }

  public SeasonStatus statusAt(Instant now, ZoneId zone) {
    if (finalizedAt != null) {
      return SeasonStatus.FINALIZED;
    }
    if (now.isBefore(startsAt(zone))) {
      return SeasonStatus.UPCOMING;
    }
    return now.isBefore(endsAt(zone)) ? SeasonStatus.RUNNING : SeasonStatus.PENDING_FINALIZE;
  }
}
