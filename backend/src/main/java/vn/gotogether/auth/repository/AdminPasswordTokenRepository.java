package vn.gotogether.auth.repository;

import jakarta.persistence.LockModeType;
import java.time.Instant;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import vn.gotogether.auth.domain.AdminPasswordToken;
import vn.gotogether.auth.domain.AdminPasswordTokenPurpose;

public interface AdminPasswordTokenRepository extends JpaRepository<AdminPasswordToken, Long> {

  /** Khóa dòng: hai lần bấm cùng lúc chỉ một lần dùng được link. */
  @Lock(LockModeType.PESSIMISTIC_WRITE)
  Optional<AdminPasswordToken> findByTokenHash(String tokenHash);

  /** Không khóa dòng: dùng trong giao dịch chỉ đọc (kiểm tra link khi mở trang). */
  Optional<AdminPasswordToken> findOneByTokenHash(String tokenHash);

  /** Link cũ cùng mục đích hết tác dụng khi gửi link mới (link chỉ dùng 1 lần). */
  @Modifying
  @Query(
      """
      update AdminPasswordToken t set t.usedAt = :now
       where t.adminId = :adminId and t.purpose = :purpose and t.usedAt is null
      """)
  int invalidateAll(
      @Param("adminId") long adminId,
      @Param("purpose") AdminPasswordTokenPurpose purpose,
      @Param("now") Instant now);

  /** ADM-23: xóa tài khoản chưa kích hoạt thì xóa luôn dòng phụ thuộc. */
  @Modifying
  @Query("delete from AdminPasswordToken t where t.adminId = :adminId")
  void deleteByAdminId(@Param("adminId") long adminId);
}
