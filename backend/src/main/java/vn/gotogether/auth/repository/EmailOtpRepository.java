package vn.gotogether.auth.repository;

import jakarta.persistence.LockModeType;
import java.time.Instant;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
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

  /** Số lần gửi mã thành công từ một IP từ {@code since} (BR-03 của APP-04, QĐ-73). */
  @Query(
      """
      select count(o) from EmailOtp o
       where o.ipAddress = :ip and o.sentAt > :since
      """)
  long countSentByIpSince(@Param("ip") String ip, @Param("since") Instant since);

  @Query(
      """
      select min(o.sentAt) from EmailOtp o
       where o.ipAddress = :ip and o.sentAt > :since
      """)
  Optional<Instant> oldestSentByIpSince(@Param("ip") String ip, @Param("since") Instant since);

  /** Số lần gửi mã thành công từ một thiết bị từ {@code since} (BR-03 của APP-04, QĐ-73). */
  @Query(
      """
      select count(o) from EmailOtp o
       where o.deviceId = :deviceId and o.sentAt > :since
      """)
  long countSentByDeviceSince(@Param("deviceId") String deviceId, @Param("since") Instant since);

  @Query(
      """
      select min(o.sentAt) from EmailOtp o
       where o.deviceId = :deviceId and o.sentAt > :since
      """)
  Optional<Instant> oldestSentByDeviceSince(
      @Param("deviceId") String deviceId, @Param("since") Instant since);

  /**
   * Mã gửi gần nhất của email theo mục đích, khóa dòng để đếm lần nhập sai không bị lệch khi gửi
   * kiểm tra đồng thời (V-02, V-03 của APP-04).
   */
  @Lock(LockModeType.PESSIMISTIC_WRITE)
  Optional<EmailOtp> findFirstByEmailNormalizedAndPurposeOrderBySentAtDescIdDesc(
      String emailNormalized, OtpPurpose purpose);

  /** Mã gửi gần nhất của email theo mục đích, không khóa (lấy đồng ý điều khoản khi gửi lại mã). */
  Optional<EmailOtp> findTopByEmailNormalizedAndPurposeOrderBySentAtDescIdDesc(
      String emailNormalized, OtpPurpose purpose);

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
