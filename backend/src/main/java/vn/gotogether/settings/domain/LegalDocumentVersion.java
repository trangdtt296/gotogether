package vn.gotogether.settings.domain;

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
import vn.gotogether.settings.api.LegalContentFormat;
import vn.gotogether.settings.api.LegalDocumentType;

/**
 * Phiên bản Điều khoản / Chính sách (ADM-26, QĐ-45). Đã đăng thì không sửa, chỉ tạo phiên bản mới
 * (BR-01). Không kế thừa {@code BaseEntity}: bảng không có cột người sửa / xóa mềm.
 *
 * <p>Số phiên bản hiển thị là {@code versionNo.versionMinor}: bắt đồng ý lại thì tăng số chính (vd
 * 3.0), sửa nhỏ không bắt đồng ý lại thì tăng số phụ (vd 3.1, A1).
 */
@Getter
@Setter
@Entity
@Table(name = "legal_document_version")
public class LegalDocumentVersion {

  @Id
  @GeneratedValue(strategy = GenerationType.IDENTITY)
  private Long id;

  @Enumerated(EnumType.STRING)
  @Column(name = "doc_type", nullable = false, length = 30)
  private LegalDocumentType docType;

  /** Số chính. */
  @Column(name = "version_no", nullable = false)
  private int versionNo;

  /** Số phụ (A1). */
  @Column(name = "version_minor", nullable = false)
  private int versionMinor;

  /** Nội dung văn bản do Admin đăng ở ADM-26, định dạng theo {@link #contentFormat}. */
  @Column(name = "content", nullable = false)
  private String content;

  @Enumerated(EnumType.STRING)
  @Column(name = "content_format", nullable = false, length = 10)
  private LegalContentFormat contentFormat = LegalContentFormat.HTML;

  @Column(name = "change_summary", length = 300)
  private String changeSummary;

  @Column(name = "effective_at", nullable = false)
  private Instant effectiveAt;

  /** Người dùng đã đăng nhập phải đồng ý lại (BR-02, QĐ-45). */
  @Column(name = "require_reconsent", nullable = false)
  private boolean requireReconsent;

  @Column(name = "published_at", nullable = false)
  private Instant publishedAt;

  /** Id tài khoản admin đã đăng. */
  @Column(name = "published_by", length = 100)
  private String publishedBy;

  /** Số phiên bản hiển thị, vd {@code 2.1}. */
  public String label() {
    return versionNo + "." + versionMinor;
  }
}
