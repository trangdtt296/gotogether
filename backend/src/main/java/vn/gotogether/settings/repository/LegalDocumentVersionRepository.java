package vn.gotogether.settings.repository;

import java.time.Instant;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import vn.gotogether.settings.api.LegalDocumentType;
import vn.gotogether.settings.domain.LegalDocumentVersion;

public interface LegalDocumentVersionRepository extends JpaRepository<LegalDocumentVersion, Long> {

  /** Phiên bản mới nhất đã có hiệu lực tại thời điểm {@code now}. */
  Optional<LegalDocumentVersion> findFirstByDocTypeAndEffectiveAtLessThanEqualOrderByVersionNoDesc(
      LegalDocumentType docType, Instant now);
}
