package vn.gotogether.cities.repository;

import jakarta.persistence.LockModeType;
import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import vn.gotogether.cities.domain.City;
import vn.gotogether.cities.domain.CityStatus;

public interface CityRepository extends JpaRepository<City, Long> {

  List<City> findByStatusAndDeletedFalseOrderBySortOrderAscIdAsc(CityStatus status);

  boolean existsByIdAndStatusAndDeletedFalse(Long id, CityStatus status);

  List<City> findByDeletedFalseOrderBySortOrderAscIdAsc();

  Optional<City> findByIdAndDeletedFalse(Long id);

  /**
   * Khóa mọi thành phố chưa xóa khi lưu vùng, để 2 admin lưu cùng lúc không tạo vùng chồng nhau.
   */
  @Lock(LockModeType.PESSIMISTIC_WRITE)
  @Query("SELECT c FROM City c WHERE c.deleted = false ORDER BY c.id")
  List<City> lockAllActiveRows();

  /** V-02: tên trùng (không phân biệt hoa thường) với thành phố khác chưa xóa. */
  @Query(
      "SELECT COUNT(c) > 0 FROM City c WHERE c.deleted = false AND LOWER(c.name) = LOWER(:name)"
          + " AND (:excludeId IS NULL OR c.id <> :excludeId)")
  boolean existsName(@Param("name") String name, @Param("excludeId") Long excludeId);

  /** Mã duy nhất trên cả thành phố đã xóa (ràng buộc UNIQUE của cột {@code code}). */
  boolean existsByCodeIgnoreCase(String code);

  // Bảng mission, player_group, app_user thuộc module khác nhưng các module đó chưa có API đếm
  // theo thành phố (và đều phụ thuộc cities). Đếm trực tiếp ở đây để tránh phụ thuộc vòng.

  /** Số nhiệm vụ trong kho (chưa xóa) theo thành phố – cột "Nhiệm vụ" ADM-18. */
  @Query(
      value =
          "SELECT city_id AS cityId, COUNT(*) AS total FROM mission WHERE deleted = FALSE"
              + " GROUP BY city_id",
      nativeQuery = true)
  List<CityCount> countMissions();

  /** Số nhóm đang hoạt động theo thành phố – cột "Nhóm" ADM-18. */
  @Query(
      value =
          "SELECT city_id AS cityId, COUNT(*) AS total FROM player_group"
              + " WHERE deleted = FALSE AND status = 'ACTIVE' GROUP BY city_id",
      nativeQuery = true)
  List<CityCount> countActiveGroups();

  /**
   * BR-02: thành phố đã có nhiệm vụ, nhóm (kể cả đã xóa / giải tán) hoặc là thành phố chính của
   * người chơi thì không xóa được.
   */
  @Query(
      value =
          "SELECT EXISTS (SELECT 1 FROM mission WHERE city_id = :cityId)"
              + " OR EXISTS (SELECT 1 FROM player_group WHERE city_id = :cityId)"
              + " OR EXISTS (SELECT 1 FROM app_user WHERE main_city_id = :cityId)",
      nativeQuery = true)
  boolean isInUse(@Param("cityId") long cityId);

  /** Một dòng đếm theo thành phố. */
  interface CityCount {
    Long getCityId();

    Long getTotal();
  }
}
