package vn.gotogether.auth.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import vn.gotogether.auth.domain.VerificationSession;

public interface VerificationSessionRepository extends JpaRepository<VerificationSession, Long> {}
