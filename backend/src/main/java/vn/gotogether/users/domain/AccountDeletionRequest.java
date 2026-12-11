package vn.gotogether.users.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.time.Instant;
import lombok.Getter;
import lombok.Setter;

/** Yêu cầu xóa tài khoản, chờ 30 ngày (APP-42 BR-11, ADM-24). Chỉ ánh xạ các cột cần dùng. */
@Getter
@Setter
@Entity
@Table(name = "account_deletion_request")
public class AccountDeletionRequest {

  public static final String PENDING = "PENDING";
  public static final String CANCELLED = "CANCELLED";

  /** Nguồn yêu cầu: từ app (APP-42). */
  public static final String SOURCE_APP = "APP";

  @Id
  @GeneratedValue(strategy = GenerationType.IDENTITY)
  private Long id;

  @Column(name = "user_id", nullable = false)
  private Long userId;

  /** Giữ email chuẩn hóa để chặn đăng ký lại trong 30 ngày (BR-12 của APP-49). */
  @Column(name = "email_normalized", length = 254)
  private String emailNormalized;

  @Column(name = "source", nullable = false, length = 10)
  private String source;

  @Column(name = "status", nullable = false, length = 20)
  private String status;

  @Column(name = "requested_at", nullable = false)
  private Instant requestedAt;

  @Column(name = "purge_after", nullable = false)
  private Instant purgeAfter;

  @Column(name = "cancelled_at")
  private Instant cancelledAt;
}
