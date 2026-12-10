package vn.gotogether.auth.repository;

import java.time.Instant;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import vn.gotogether.auth.domain.AdminSession;

public interface AdminSessionRepository extends JpaRepository<AdminSession, Long> {

  Optional<AdminSession> findByTokenHash(String tokenHash);

  /**
   * Ghi lần thao tác cuối, chỉ khi bản ghi cũ hơn {@code before} để không ghi DB ở mọi request.
   * Điều kiện nằm trong {@code UPDATE … WHERE} nên nhiều request cùng lúc không ghi đè lẫn nhau.
   */
  @Modifying
  @Query(
      """
      update AdminSession s set s.lastActivityAt = :now
       where s.id = :id and s.lastActivityAt < :before
      """)
  int touch(@Param("id") long id, @Param("now") Instant now, @Param("before") Instant before);

  /** Hủy một phiên (đăng xuất). */
  @Modifying
  @Query("update AdminSession s set s.revokedAt = :now where s.id = :id and s.revokedAt is null")
  int revoke(@Param("id") long id, @Param("now") Instant now);

  /**
   * Hủy mọi phiên còn mở của tài khoản trừ {@code keepId} ({@code -1} = hủy hết): đặt lại / đổi mật
   * khẩu (A1, A3 của ADM-01).
   */
  @Modifying
  @Query(
      """
      update AdminSession s set s.revokedAt = :now
       where s.adminId = :adminId and s.revokedAt is null and s.id <> :keepId
      """)
  int revokeAllExcept(
      @Param("adminId") long adminId, @Param("keepId") long keepId, @Param("now") Instant now);

  /** ADM-23: xóa tài khoản chưa kích hoạt thì xóa luôn dòng phụ thuộc. */
  @Modifying
  @Query("delete from AdminSession s where s.adminId = :adminId")
  void deleteByAdminId(@Param("adminId") long adminId);
}
