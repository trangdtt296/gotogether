package vn.gotogether.stamps.service;

import java.time.Clock;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.cities.api.CityApi;
import vn.gotogether.cities.api.CityApi.CitySummary;
import vn.gotogether.shared.error.NotFoundException;
import vn.gotogether.stamps.dto.response.CityStampsResponse;
import vn.gotogether.stamps.dto.response.CityStampsResponse.CityStampSeason;
import vn.gotogether.stamps.dto.response.CityStampsResponse.CityStampSlot;
import vn.gotogether.stamps.dto.response.CityStampsResponse.CityStampWeek;
import vn.gotogether.stamps.repository.StampRepository;
import vn.gotogether.stamps.repository.StampRepository.StampRow;
import vn.gotogether.stamps.repository.StampRepository.WeekRow;

/** APP-45 Tem theo thành phố. */
@Service
@RequiredArgsConstructor
public class CityStampService {

  private static final List<String> SLOTS = List.of("EASY", "MEDIUM", "HARD");

  private final StampRepository repository;
  private final CityApi cities;
  private final Clock clock;

  /**
   * BR-01: tem đi theo tài khoản, không xét nhóm.
   *
   * @param seasonId mùa đang chọn; {@code null} hoặc không thuộc bộ lọc thì lấy mùa hiện tại
   */
  @Transactional(readOnly = true)
  public CityStampsResponse cityStamps(long userId, long cityId, Long seasonId) {
    Instant now = Instant.now(clock);
    CitySummary city =
        cities.list().stream()
            .filter(c -> c.id() == cityId)
            .findFirst()
            .orElseThrow(() -> new NotFoundException("Không tìm thấy thành phố."));

    var seasons = repository.seasons(userId, cityId, now);
    // Luồng chính bước 2: mặc định mùa hiện tại; không có mùa đang chạy thì mùa mới nhất
    Long season =
        Optional.ofNullable(seasonId)
            .filter(id -> seasons.stream().anyMatch(s -> s.id() == id))
            .or(() -> repository.runningSeason(cityId, now))
            .orElse(seasons.isEmpty() ? null : seasons.getFirst().id());

    List<StampRow> stamps = season == null ? List.of() : repository.stamps(userId, season);
    List<CityStampWeek> weeks =
        season == null
            ? List.of()
            : repository.weeks(season).reversed().stream()
                // Tuần chưa tới chưa thể có tem nên không hiện
                .filter(w -> !now.isBefore(w.startAt()))
                .map(w -> week(w, stamps))
                .toList();
    var total = repository.cityTotal(userId, cityId);
    return new CityStampsResponse(
        cityId,
        city.name(),
        total.stamps(),
        total.seasons(),
        season,
        seasons.stream().map(s -> new CityStampSeason(s.id(), s.name())).toList(),
        weeks);
  }

  // BR-03: mỗi tuần 3 ô thường; BR-04: MVP không có ô bí mật
  private static CityStampWeek week(WeekRow w, List<StampRow> stamps) {
    return new CityStampWeek(
        w.weekNo(),
        SLOTS.stream()
            .map(
                difficulty ->
                    new CityStampSlot(
                        difficulty,
                        stamps.stream()
                            .filter(s -> s.weekId() == w.id() && s.slot().equals(difficulty))
                            .findFirst()
                            .map(StampRow::missionId)
                            .orElse(null)))
            .toList());
  }
}
