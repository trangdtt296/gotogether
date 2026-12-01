package vn.gotogether.auth.repository;

import java.time.Instant;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import vn.gotogether.auth.api.SessionRevokeReason;
import vn.gotogether.auth.domain.UserSession;

public interface UserSessionRepository extends JpaRepository<UserSession, Long> {

  Optional<UserSession> findByTokenHash(String tokenHash);

  /** Hủy mọi phiên còn hiệu lực của người dùng. */
  @Modifying
  @Query(
      """
      update UserSession s
         set s.revokedAt = :now, s.revokeReason = :reason
       where s.userId = :userId and s.revokedAt is null
      """)
  int revokeAll(
      @Param("userId") long userId,
      @Param("now") Instant now,
      @Param("reason") SessionRevokeReason reason);

  /** Hủy mọi phiên còn hiệu lực của người dùng, trừ phiên {@code keepId}. */
  @Modifying
  @Query(
      """
      update UserSession s
         set s.revokedAt = :now, s.revokeReason = :reason
       where s.userId = :userId and s.revokedAt is null and s.id <> :keepId
      """)
  int revokeAllExcept(
      @Param("userId") long userId,
      @Param("keepId") long keepId,
      @Param("now") Instant now,
      @Param("reason") SessionRevokeReason reason);
}
