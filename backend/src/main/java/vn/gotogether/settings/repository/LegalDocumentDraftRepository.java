package vn.gotogether.settings.repository;

import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import vn.gotogether.settings.api.LegalDocumentType;
import vn.gotogether.settings.domain.LegalDocumentDraft;

public interface LegalDocumentDraftRepository extends JpaRepository<LegalDocumentDraft, Long> {

  /** Bản nháp của một văn bản, sửa gần nhất trước (ADM-26). */
  List<LegalDocumentDraft> findByDocTypeOrderByUpdatedAtDescIdDesc(LegalDocumentType docType);

  Optional<LegalDocumentDraft> findByIdAndDocType(Long id, LegalDocumentType docType);
}
