package vn.gotogether.users.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.time.Instant;
import lombok.Getter;
import lombok.Setter;

/** Bản ghi đồng ý một phiên bản văn bản (QĐ-45, BR-10 của APP-03). */
@Getter
@Setter
@Entity
@Table(name = "user_consent")
public class UserConsent {

  /** Kênh đồng ý (cột {@code source}). */
  public enum Source {
    REGISTER,
    SOCIAL_SIGNUP,
    RECONSENT
  }

  @Id
  @GeneratedValue(strategy = GenerationType.IDENTITY)
  private Long id;

  @Column(name = "user_id")
  private Long userId;

  @Column(name = "document_version_id", nullable = false)
  private Long documentVersionId;

  @Enumerated(EnumType.STRING)
  @Column(name = "source", nullable = false, length = 20)
  private Source source;

  @Column(name = "consented_at", nullable = false)
  private Instant consentedAt;

  @Column(name = "ip_address", length = 45)
  private String ipAddress;

  @Column(name = "created_at", nullable = false)
  private Instant createdAt;
}
