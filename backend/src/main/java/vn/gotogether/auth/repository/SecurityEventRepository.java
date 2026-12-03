package vn.gotogether.auth.repository;

import java.time.Instant;
import java.util.Collection;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import vn.gotogether.auth.domain.SecurityEvent;
import vn.gotogether.auth.domain.SecurityEventType;

public interface SecurityEventRepository extends JpaRepository<SecurityEvent, Long> {

  /** Số lần thất bại của một IP từ thời điểm {@code since} (BR-13 của APP-03). */
  @Query(
      """
      select count(e) from SecurityEvent e
       where e.ipAddress = :ip and e.eventType in :types and e.occurredAt > :since
      """)
  long countByIp(
      @Param("ip") String ip,
      @Param("types") Collection<SecurityEventType> types,
      @Param("since") Instant since);

  /** Số lần thất bại của một thiết bị từ thời điểm {@code since} (BR-13 của APP-03). */
  @Query(
      """
      select count(e) from SecurityEvent e
       where e.deviceId = :deviceId and e.eventType in :types and e.occurredAt > :since
      """)
  long countByDevice(
      @Param("deviceId") String deviceId,
      @Param("types") Collection<SecurityEventType> types,
      @Param("since") Instant since);

  /** Lần thất bại cũ nhất của IP còn trong cửa sổ, để tính số phút phải chờ (MSG-03-10). */
  @Query(
      """
      select min(e.occurredAt) from SecurityEvent e
       where e.ipAddress = :ip and e.eventType in :types and e.occurredAt > :since
      """)
  Optional<Instant> oldestByIp(
      @Param("ip") String ip,
      @Param("types") Collection<SecurityEventType> types,
      @Param("since") Instant since);

  /** Lần thất bại cũ nhất của thiết bị còn trong cửa sổ (MSG-03-10). */
  @Query(
      """
      select min(e.occurredAt) from SecurityEvent e
       where e.deviceId = :deviceId and e.eventType in :types and e.occurredAt > :since
      """)
  Optional<Instant> oldestByDevice(
      @Param("deviceId") String deviceId,
      @Param("types") Collection<SecurityEventType> types,
      @Param("since") Instant since);

  long countByUserIdAndEventTypeAndOccurredAtAfter(
      Long userId, SecurityEventType eventType, Instant since);
}
