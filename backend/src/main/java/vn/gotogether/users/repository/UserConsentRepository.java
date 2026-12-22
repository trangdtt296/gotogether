package vn.gotogether.users.repository;

import java.util.Collection;
import java.util.List;
import java.util.Set;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import vn.gotogether.users.domain.UserConsent;

public interface UserConsentRepository extends JpaRepository<UserConsent, Long> {

  /** Số lượt đồng ý theo phiên bản văn bản (ADM-26 luồng chính bước 1). */
  interface VersionConsentCount {
    Long getVersionId();

    long getTotal();
  }

  @Query("select c.documentVersionId from UserConsent c where c.userId = :userId")
  Set<Long> findDocumentVersionIds(@Param("userId") long userId);

  @Query(
      """
      select c.documentVersionId as versionId, count(c) as total
      from UserConsent c
      where c.documentVersionId in :versionIds
      group by c.documentVersionId
      """)
  List<VersionConsentCount> countByVersionIds(@Param("versionIds") Collection<Long> versionIds);
}
