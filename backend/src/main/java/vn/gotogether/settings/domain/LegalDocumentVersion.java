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
import vn.gotogether.settings.api.LegalDocumentType;

/**
 * Phiên bản Điều khoản / Chính sách (ADM-26, QĐ-45). Đã đăng thì không sửa. Không kế thừa {@code
 * BaseEntity}: bảng không có cột người sửa / xóa mềm. Chỉ ánh xạ các cột cần đọc.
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

  @Column(name = "version_no", nullable = false)
  private int versionNo;

  /** Nội dung văn bản do Admin đăng ở ADM-26 (văn bản thường, xuống dòng bằng ). */
  @Column(name = "content", nullable = false)
  private String content;

  @Column(name = "change_summary", length = 300)
  private String changeSummary;

  @Column(name = "effective_at", nullable = false)
  private Instant effectiveAt;
}
