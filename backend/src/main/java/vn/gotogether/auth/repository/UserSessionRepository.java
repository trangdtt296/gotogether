package vn.gotogether.auth.repository;

import jakarta.persistence.LockModeType;
import java.time.Instant;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import vn.gotogether.auth.api.SessionRevokeReason;
import vn.gotogether.auth.domain.UserSession;

public interface UserSessionRepository extends JpaRepository<UserSession, Long> {

  /**
   * Phiên theo refresh token, khóa dòng ({@code SELECT … FOR UPDATE}) để hai lần làm mới cùng lúc
   * bằng cùng một token chỉ một lần thành công; lần sau chờ lần trước commit rồi không còn khớp
   * token cũ nữa (APP-03 BR-09).
   */
  @Lock(LockModeType.PESSIMISTIC_WRITE)
  @Query("select s from UserSession s where s.tokenHash = :hash")
  Optional<UserSession> lockByTokenHash(@Param("hash") String tokenHash);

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
