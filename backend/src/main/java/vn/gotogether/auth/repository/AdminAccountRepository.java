package vn.gotogether.auth.repository;

import jakarta.persistence.LockModeType;
import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import vn.gotogether.auth.domain.AdminAccount;
import vn.gotogether.auth.domain.AdminAccountStatus;
import vn.gotogether.shared.security.AdminRole;

public interface AdminAccountRepository extends JpaRepository<AdminAccount, Long> {

  /**
   * ADM-01 BR-02: email không phân biệt hoa thường. Khóa dòng để bộ đếm sai mật khẩu không bị ghi
   * đè khi nhiều lần đăng nhập chạy cùng lúc (BR-03).
   */
  @Lock(LockModeType.PESSIMISTIC_WRITE)
  @Query("select a from AdminAccount a where lower(a.email) = lower(:email) and a.deleted = false")
  Optional<AdminAccount> findByEmailForUpdate(@Param("email") String email);

  @Lock(LockModeType.PESSIMISTIC_WRITE)
  @Query("select a from AdminAccount a where a.id = :id and a.deleted = false")
  Optional<AdminAccount> findByIdForUpdate(@Param("id") long id);

  @Query(
      "select a.email from AdminAccount a"
          + " where a.role = :role and a.status = :status and a.deleted = false")
  List<String> findEmails(
      @Param("role") AdminRole role, @Param("status") AdminAccountStatus status);
}
