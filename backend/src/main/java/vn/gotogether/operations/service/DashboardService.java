package vn.gotogether.operations.service;

import java.time.Clock;
import java.time.DayOfWeek;
import java.time.Instant;
import java.time.LocalDate;
import java.time.YearMonth;
import java.time.temporal.ChronoUnit;
import java.time.temporal.TemporalAdjusters;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.function.Predicate;
import java.util.stream.LongStream;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.cities.api.CityApi;
import vn.gotogether.cities.api.CityApi.CitySummary;
import vn.gotogether.operations.dto.DashboardResponse;
import vn.gotogether.operations.dto.DashboardResponse.ActiveWeek;
import vn.gotogether.operations.dto.DashboardResponse.AgeGroup;
import vn.gotogether.operations.dto.DashboardResponse.DashboardCity;
import vn.gotogether.operations.dto.DashboardResponse.DashboardSeason;
import vn.gotogether.operations.dto.DashboardResponse.GoKillMonth;
import vn.gotogether.operations.repository.DashboardRepository;
import vn.gotogether.operations.repository.DashboardRepository.AgeRow;
import vn.gotogether.operations.repository.DashboardRepository.MissionRate;
import vn.gotogether.operations.repository.DashboardRepository.MonthRow;
import vn.gotogether.operations.repository.DashboardRepository.Scope;
import vn.gotogether.operations.repository.DashboardRepository.SeasonRow;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;

/** ADM-02 Dashboard: chỉ đọc. */
@Service
@RequiredArgsConstructor
public class DashboardService {

  private static final int TREND_MONTHS = 4;

  /** BR-03: ô có ít người hơn mức này không trả số thật. */
  private static final int MIN_CELL = 5;

  private final DashboardRepository repository;
  private final DashboardCache cache;
  private final CityApi cities;
  private final SystemParameterApi params;
  private final Clock clock;

  private record Key(Long cityId, Long seasonId, YearMonth month) {}

  private record AgeRange(String label, int from, int to) {}

  private static final List<AgeRange> AGES =
      List.of(
          new AgeRange("16–18", 0, 18),
          new AgeRange("19–22", 19, 22),
          new AgeRange("23–27", 23, 27),
          new AgeRange("28–35", 28, 35),
          new AgeRange("Trên 35", 36, Integer.MAX_VALUE));

  /**
   * Giá trị lọc {@code null} hoặc không còn hợp lệ thì dùng mặc định: tất cả thành phố, mùa mới
   * nhất đã bắt đầu, tháng mới nhất.
   */
  @Transactional(readOnly = true)
  public DashboardResponse dashboard(Long cityId, Long seasonId, YearMonth month) {
    List<CitySummary> all = cities.list();
    Long city =
        all.stream().map(CitySummary::id).filter(id -> id.equals(cityId)).findFirst().orElse(null);
    LocalDate today = LocalDate.now(clock);
    // Mỗi thành phố có mùa riêng: chưa chọn thành phố thì không lọc theo mùa
    List<SeasonRow> seasons = city == null ? List.of() : repository.seasons(city, today);
    SeasonRow season =
        seasons.stream()
            .filter(s -> seasonId != null && s.id() == seasonId)
            .findFirst()
            .orElseGet(() -> seasons.isEmpty() ? null : seasons.getFirst());
    List<YearMonth> months = months(season, today);
    YearMonth selected = months.contains(month) ? month : months.getFirst();
    return cache.get(
        new Key(city, season == null ? null : season.id(), selected),
        () -> compute(all, city, seasons, season, months, selected, today));
  }

  private DashboardResponse compute(
      List<CitySummary> all,
      Long city,
      List<SeasonRow> seasons,
      SeasonRow season,
      List<YearMonth> months,
      YearMonth month,
      LocalDate today) {
    Scope scope = new Scope(city, season == null ? null : season.id());
    Instant from = startOf(month.atDay(1));
    Instant to = startOf(month.plusMonths(1).atDay(1));
    int target = params.getInt(ParamKey.SYSTEM_GO_KILL_TARGET_PERCENT);

    List<LocalDate> weekStarts = weekStarts(season, month, today);
    LocalDate previousWeek = weekStarts.isEmpty() ? null : weekStarts.getLast().minusWeeks(1);
    // Tuần đầu mùa không có tuần trước để so
    boolean hasPrevious =
        previousWeek != null && (season == null || !previousWeek.isBefore(season.startDate()));
    MissionRate missions = repository.missionRate(scope, from, to);
    // Tháng đầu tiên không có tháng trước để so
    boolean hasPreviousMonth = months.contains(month.minusMonths(1));
    Instant previousFrom = startOf(month.minusMonths(1).atDay(1));

    return new DashboardResponse(
        city,
        all.stream().map(c -> new DashboardCity(c.id(), c.name())).toList(),
        scope.seasonId(),
        seasons.stream()
            .map(s -> new DashboardSeason(s.id(), s.name(), !today.isAfter(s.endDate())))
            .toList(),
        month.toString(),
        months.stream().map(YearMonth::toString).toList(),
        target,
        trend(scope, months, month, target),
        weekStarts.stream()
            .map(w -> new ActiveWeek(w, w.plusDays(6), activeGroups(scope, w)))
            .toList(),
        hasPrevious ? activeGroups(scope, previousWeek) : null,
        repository.completions(scope, from, to),
        hasPreviousMonth ? repository.completions(scope, previousFrom, from) : null,
        missions.attempted(),
        missions.completed(),
        repository.newUsers(city, from, to),
        hasPreviousMonth ? repository.newUsers(city, previousFrom, from) : null,
        ages(city, month, to),
        Instant.now(clock));
  }

  /** Các tháng có trong mùa (hoặc từ mùa đầu tiên) tới hôm nay, mới nhất trước. */
  private List<YearMonth> months(SeasonRow season, LocalDate today) {
    YearMonth last = YearMonth.from(today);
    YearMonth first = last;
    if (season != null) {
      first = YearMonth.from(season.startDate());
      YearMonth end = YearMonth.from(season.endDate());
      last = end.isBefore(last) ? end : last;
    } else {
      LocalDate start = repository.firstSeasonStart().orElse(today);
      first = start.isAfter(today) ? last : YearMonth.from(start);
    }
    List<YearMonth> months = new ArrayList<>();
    for (YearMonth m = last; !m.isBefore(first); m = m.minusMonths(1)) {
      months.add(m);
    }
    return months;
  }

  /** Luồng chính 2: xu hướng theo tháng, tháng đang xem ở cuối. */
  private List<GoKillMonth> trend(
      Scope scope, List<YearMonth> months, YearMonth month, int target) {
    YearMonth oldest = month.minusMonths(TREND_MONTHS - 1L);
    YearMonth from = oldest.isBefore(months.getLast()) ? months.getLast() : oldest;
    Map<YearMonth, MonthRow> rows = repository.goKill(scope, from, month, clock.getZone());
    List<GoKillMonth> trend = new ArrayList<>();
    for (YearMonth m = from; !m.isAfter(month); m = m.plusMonths(1)) {
      MonthRow r = rows.getOrDefault(m, new MonthRow(0, 0));
      trend.add(
          new GoKillMonth(
              m.toString(),
              r.active(),
              r.achieved(),
              r.active() == 0 ? null : Math.round(r.achieved() * 1000.0 / r.active()) / 10.0,
              r.active() > 0 && r.achieved() * 100 >= target * r.active()));
    }
    return trend;
  }

  /**
   * Ngày đầu các tuần có ngày trong tháng và đã bắt đầu. Có mùa thì là tuần chơi, 7 ngày từ ngày
   * bắt đầu mùa (QĐ-75); không thì Thứ Hai – Chủ nhật vì tuần của mỗi thành phố lệch nhau.
   */
  private static List<LocalDate> weekStarts(SeasonRow season, YearMonth month, LocalDate today) {
    LocalDate first = month.atDay(1);
    LocalDate last = month.atEndOfMonth().isAfter(today) ? today : month.atEndOfMonth();
    LocalDate start;
    if (season == null) {
      start = first.with(TemporalAdjusters.previousOrSame(DayOfWeek.MONDAY));
    } else {
      long days = Math.max(0, ChronoUnit.DAYS.between(season.startDate(), first));
      start = season.startDate().plusWeeks(days / 7);
      last = season.endDate().isBefore(last) ? season.endDate() : last;
    }
    List<LocalDate> starts = new ArrayList<>();
    for (LocalDate w = start; !w.isAfter(last); w = w.plusWeeks(1)) {
      starts.add(w);
    }
    return starts;
  }

  private long activeGroups(Scope scope, LocalDate weekStart) {
    return repository.activeGroups(scope, startOf(weekStart), startOf(weekStart.plusWeeks(1)));
  }

  /** BR-03: tuổi = năm của tháng đang xem trừ năm sinh. */
  private List<AgeGroup> ages(Long city, YearMonth month, Instant before) {
    List<AgeRow> rows = repository.ages(city, before);
    if (rows.isEmpty()) {
      return List.of();
    }
    return AGES.stream()
        .map(
            range -> {
              List<AgeRow> in =
                  rows.stream()
                      .filter(
                          r -> {
                            int age = month.getYear() - r.birthYear();
                            return age >= range.from() && age <= range.to();
                          })
                      .toList();
              return new AgeGroup(
                  range.label(),
                  cell(in, "MALE"::equals),
                  cell(in, "FEMALE"::equals),
                  cell(in, g -> !"MALE".equals(g) && !"FEMALE".equals(g)));
            })
        .toList();
  }

  private static Long cell(List<AgeRow> rows, Predicate<String> gender) {
    long users =
        rows.stream()
            .filter(r -> gender.test(r.gender()))
            .flatMapToLong(r -> LongStream.of(r.users()))
            .sum();
    return users > 0 && users < MIN_CELL ? null : users;
  }

  private Instant startOf(LocalDate date) {
    return date.atStartOfDay(clock.getZone()).toInstant();
  }
}
