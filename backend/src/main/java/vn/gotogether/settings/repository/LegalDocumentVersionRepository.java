package vn.gotogether.settings.repository;

import jakarta.persistence.LockModeType;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import vn.gotogether.settings.api.LegalDocumentType;
import vn.gotogether.settings.domain.LegalDocumentVersion;

public interface LegalDocumentVersionRepository extends JpaRepository<LegalDocumentVersion, Long> {

  /**
   * Phiên bản đang hiệu lực: mới nhất đã tới giờ hiệu lực tại {@code now}. Thời điểm hiệu lực tăng
   * theo số phiên bản (ADM-26 BR-01), nên sắp theo số phiên bản cũng là sắp theo thời điểm.
   */
  Optional<LegalDocumentVersion>
      findFirstByDocTypeAndEffectiveAtLessThanEqualOrderByVersionNoDescVersionMinorDesc(
          LegalDocumentType docType, Instant now);

  /** Mọi phiên bản của một văn bản, mới nhất trước (ADM-26 luồng chính bước 1). */
  List<LegalDocumentVersion> findByDocTypeOrderByVersionNoDescVersionMinorDesc(
      LegalDocumentType docType);

  /**
   * Phiên bản mới nhất (kể cả đã lên lịch), khóa dòng để 2 admin đăng cùng lúc không trùng số phiên
   * bản. Văn bản chưa có phiên bản nào thì ràng buộc unique của bảng chặn trùng.
   */
  @Lock(LockModeType.PESSIMISTIC_WRITE)
  Optional<LegalDocumentVersion> findFirstByDocTypeOrderByVersionNoDescVersionMinorDesc(
      LegalDocumentType docType);

  Optional<LegalDocumentVersion>
      findFirstByDocTypeAndRequireReconsentTrueAndEffectiveAtLessThanEqualOrderByVersionNoDescVersionMinorDesc(
          LegalDocumentType docType, Instant now);

  List<LegalDocumentVersion> findByDocTypeAndVersionNoGreaterThanEqual(
      LegalDocumentType docType, int versionNo);
}
