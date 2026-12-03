package vn.gotogether.auth.repository;

import java.time.Instant;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import vn.gotogether.auth.domain.EmailOtp;
import vn.gotogether.auth.domain.OtpPurpose;

public interface EmailOtpRepository extends JpaRepository<EmailOtp, Long> {

  /** Số lần gửi mã thành công cho email từ {@code since}, mọi mục đích (BR-03 của APP-04). */
  @Query(
      """
      select count(o) from EmailOtp o
       where o.emailNormalized = :email and o.sentAt > :since
      """)
  long countSentSince(@Param("email") String emailNormalized, @Param("since") Instant since);

  /** Lần gửi cũ nhất còn trong cửa sổ, để tính số phút phải chờ (MSG-49-09, MSG-04-05). */
  @Query(
      """
      select min(o.sentAt) from EmailOtp o
       where o.emailNormalized = :email and o.sentAt > :since
      """)
  Optional<Instant> oldestSentSince(
      @Param("email") String emailNormalized, @Param("since") Instant since);

  /** Mã mới làm mã cũ cùng email, cùng mục đích hết hiệu lực (BR-02 của APP-04). */
  @Modifying
  @Query(
      """
      update EmailOtp o set o.invalidatedAt = :now
       where o.emailNormalized = :email and o.purpose = :purpose
         and o.invalidatedAt is null and o.verifiedAt is null
      """)
  int invalidateActive(
      @Param("email") String emailNormalized,
      @Param("purpose") OtpPurpose purpose,
      @Param("now") Instant now);
}
