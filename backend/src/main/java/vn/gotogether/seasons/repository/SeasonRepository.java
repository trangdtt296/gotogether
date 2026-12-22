package vn.gotogether.seasons.repository;

import jakarta.persistence.LockModeType;
import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import vn.gotogether.seasons.domain.Season;

public interface SeasonRepository extends JpaRepository<Season, Long> {

  List<Season> findByDeletedFalseOrderByStartDateDesc();

  @Lock(LockModeType.PESSIMISTIC_WRITE)
  @Query("select s from Season s where s.id = :id and s.deleted = false")
  Optional<Season> findByIdForUpdate(@Param("id") long id);
}
