package vn.gotogether.cities.repository;

import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;
import vn.gotogether.cities.domain.City;

public interface CityRepository extends JpaRepository<City, Long> {

  List<City> findByStatusAndDeletedFalseOrderBySortOrderAscIdAsc(String status);

  boolean existsByIdAndStatusAndDeletedFalse(Long id, String status);
}
