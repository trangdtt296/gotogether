package vn.gotogether.users.repository;

import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import vn.gotogether.users.api.IdentityProvider;
import vn.gotogether.users.domain.UserIdentity;

public interface UserIdentityRepository extends JpaRepository<UserIdentity, Long> {

  Optional<UserIdentity> findByProviderAndProviderSubject(
      IdentityProvider provider, String providerSubject);

  List<UserIdentity> findByUserId(Long userId);

  boolean existsByUserIdAndProvider(Long userId, IdentityProvider provider);

  Optional<UserIdentity> findByUserIdAndProvider(Long userId, IdentityProvider provider);
}
