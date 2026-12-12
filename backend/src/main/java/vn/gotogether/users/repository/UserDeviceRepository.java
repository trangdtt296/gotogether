package vn.gotogether.users.repository;

import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import vn.gotogether.users.domain.UserDevice;

public interface UserDeviceRepository extends JpaRepository<UserDevice, Long> {

  Optional<UserDevice> findByUserIdAndDeviceId(Long userId, String deviceId);

  /** FID chỉ thuộc 1 máy (chỉ mục duy nhất): gỡ khỏi máy khác trước khi gán. */
  @Modifying
  @Query(
      "UPDATE UserDevice d SET d.pushToken = NULL WHERE d.pushToken = :token AND d.id <> :keepId")
  int clearTokenElsewhere(String token, Long keepId);

  @Modifying
  @Query(
      "UPDATE UserDevice d SET d.pushToken = NULL WHERE d.userId = :userId AND d.deviceId = :deviceId")
  int clearToken(Long userId, String deviceId);
}
