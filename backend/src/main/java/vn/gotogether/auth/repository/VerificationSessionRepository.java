package vn.gotogether.auth.repository;

import jakarta.persistence.LockModeType;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import vn.gotogether.auth.domain.VerificationSession;

public interface VerificationSessionRepository extends JpaRepository<VerificationSession, Long> {

  /** Khóa dòng để phiên dùng 1 lần không bị hai yêu cầu cùng lúc dùng chung (BR-09 của APP-52). */
  @Lock(LockModeType.PESSIMISTIC_WRITE)
  @Query("select s from VerificationSession s where s.tokenHash = :hash")
  Optional<VerificationSession> lockByTokenHash(@Param("hash") String tokenHash);
}
