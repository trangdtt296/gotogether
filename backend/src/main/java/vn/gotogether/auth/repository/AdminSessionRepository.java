package vn.gotogether.auth.repository;

import java.time.Instant;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import vn.gotogether.auth.domain.AdminSession;

public interface AdminSessionRepository extends JpaRepository<AdminSession, Long> {

  /**
   * Ghi lần thao tác cuối, chỉ khi bản ghi cũ hơn {@code before} để không ghi DB ở mọi request.
   * Điều kiện nằm trong {@code UPDATE … WHERE} nên nhiều request cùng lúc không ghi đè lẫn nhau.
   */
  @Modifying
  @Query(
      """
      update AdminSession s set s.lastActivityAt = :now
       where s.id = :id and s.lastActivityAt < :before
      """)
  int touch(@Param("id") long id, @Param("now") Instant now, @Param("before") Instant before);
}
