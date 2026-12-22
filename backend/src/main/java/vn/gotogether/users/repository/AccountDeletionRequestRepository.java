package vn.gotogether.users.repository;

import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import vn.gotogether.users.domain.AccountDeletionRequest;

public interface AccountDeletionRequestRepository
    extends JpaRepository<AccountDeletionRequest, Long> {

  Optional<AccountDeletionRequest> findFirstByUserIdAndStatusOrderByRequestedAtDesc(
      Long userId, String status);
}
