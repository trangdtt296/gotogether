package vn.gotogether.users.repository;

import jakarta.persistence.LockModeType;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import vn.gotogether.users.api.AccountStatus;
import vn.gotogether.users.domain.AppUser;

public interface AppUserRepository extends JpaRepository<AppUser, Long> {

  /** Khóa dòng khi đăng nhập bằng mật khẩu để bộ đếm sai không bị ghi đè (BR-05 của APP-03). */
  @Lock(LockModeType.PESSIMISTIC_WRITE)
  @Query("select u from AppUser u where u.username = :username and u.status <> 'DELETED'")
  Optional<AppUser> lockByUsername(@Param("username") String username);

  @Lock(LockModeType.PESSIMISTIC_WRITE)
  @Query("select u from AppUser u where u.emailNormalized = :email and u.status <> 'DELETED'")
  Optional<AppUser> lockByEmailNormalized(@Param("email") String emailNormalized);

  /** Khóa dòng khi đổi mật khẩu ở APP-51 (bộ đếm sai mật khẩu chung với APP-03, BR-04). */
  @Lock(LockModeType.PESSIMISTIC_WRITE)
  @Query("select u from AppUser u where u.id = :id and u.status <> 'DELETED'")
  Optional<AppUser> lockActiveById(@Param("id") long id);

  @Query("select u from AppUser u where u.emailNormalized = :email and u.status <> 'DELETED'")
  Optional<AppUser> findActiveByEmailNormalized(@Param("email") String emailNormalized);

  boolean existsByUsername(String username);

  /** Số tài khoản theo trạng thái (ADM-26 MSG-A26-01: số người sẽ được hỏi đồng ý lại). */
  long countByStatus(AccountStatus status);
}
