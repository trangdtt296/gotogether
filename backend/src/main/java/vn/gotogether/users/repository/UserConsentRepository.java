package vn.gotogether.users.repository;

import org.springframework.data.jpa.repository.JpaRepository;
import vn.gotogether.users.domain.UserConsent;

public interface UserConsentRepository extends JpaRepository<UserConsent, Long> {}
