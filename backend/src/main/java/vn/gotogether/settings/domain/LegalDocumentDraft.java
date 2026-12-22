package vn.gotogether.settings.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.Table;
import java.time.Instant;
import lombok.Getter;
import lombok.Setter;
import vn.gotogether.settings.api.LegalDocumentType;
import vn.gotogether.shared.persistence.BaseEntity;

/**
 * Bản nháp phiên bản mới của Điều khoản / Chính sách (ADM-26): lưu dở, chưa kiểm tra V-01, V-02,
 * chưa có số phiên bản (máy chủ cấp khi đăng). Đăng xong hoặc xóa thì xóa hẳn dòng.
 */
@Getter
@Setter
@Entity
@Table(name = "legal_document_draft")
public class LegalDocumentDraft extends BaseEntity {

  @Enumerated(EnumType.STRING)
  @Column(name = "doc_type", nullable = false, length = 30)
  private LegalDocumentType docType;

  /** HTML đã lọc ({@code LegalContentFormat.HTML}). */
  @Column(name = "content", nullable = false)
  private String content = "";

  @Column(name = "change_summary", length = 300)
  private String changeSummary;

  /** Thời điểm hiệu lực dự kiến, chưa đặt thì null. */
  @Column(name = "effective_at")
  private Instant effectiveAt;

  @Column(name = "require_reconsent", nullable = false)
  private boolean requireReconsent = true;
}
