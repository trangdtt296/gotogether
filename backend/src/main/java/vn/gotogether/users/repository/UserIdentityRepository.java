package vn.gotogether.users.repository;

import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import vn.gotogether.users.api.IdentityProvider;
import vn.gotogether.users.domain.UserIdentity;

public interface UserIdentityRepository extends JpaRepository<UserIdentity, Long> {

  Optional<UserIdentity> findByProviderAndProviderSubject(
      IdentityProvider provider, String providerSubject);

  boolean existsByUserIdAndProvider(Long userId, IdentityProvider provider);
}
