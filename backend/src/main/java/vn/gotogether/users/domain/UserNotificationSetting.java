package vn.gotogether.users.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.time.Instant;
import lombok.Getter;
import lombok.Setter;

/**
 * 4 công tắc thông báo của người dùng (APP-42 BR-01). Chưa có dòng nghĩa là bật hết (mặc định).
 * Khóa chính là {@code user_id} nên không kế thừa {@code BaseEntity}.
 */
@Getter
@Setter
@Entity
@Table(name = "user_notification_setting")
public class UserNotificationSetting {

  @Id
  @Column(name = "user_id")
  private Long userId;

  /** Nhiệm vụ mới và nhắc hạn. */
  @Column(name = "new_mission_enabled", nullable = false)
  private boolean newMissionEnabled = true;

  /** Hoạt động của nhóm. */
  @Column(name = "group_activity_enabled", nullable = false)
  private boolean groupActivityEnabled = true;

  /** Đề xuất, huy hiệu, voucher. */
  @Column(name = "proposal_badge_voucher_enabled", nullable = false)
  private boolean proposalBadgeVoucherEnabled = true;

  /** Sự kiện và vé. */
  @Column(name = "event_ticket_enabled", nullable = false)
  private boolean eventTicketEnabled = true;

  @Column(name = "updated_at")
  private Instant updatedAt;
}
