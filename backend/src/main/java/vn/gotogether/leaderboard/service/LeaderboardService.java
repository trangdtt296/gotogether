package vn.gotogether.leaderboard.service;

import java.time.Clock;
import java.time.Instant;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.cities.api.CityApi;
import vn.gotogether.cities.api.CityApi.CitySummary;
import vn.gotogether.leaderboard.dto.response.LeaderboardResponse;
import vn.gotogether.leaderboard.dto.response.LeaderboardResponse.LeaderboardEntry;
import vn.gotogether.leaderboard.dto.response.LeaderboardResponse.LeaderboardOption;
import vn.gotogether.leaderboard.repository.LeaderboardRepository;
import vn.gotogether.leaderboard.repository.LeaderboardRepository.RankRow;
import vn.gotogether.leaderboard.repository.LeaderboardRepository.SeasonRow;
import vn.gotogether.shared.storage.FileStorage;

/** APP-27 Bảng xếp hạng theo thành phố và mùa. */
@Service
@RequiredArgsConstructor
public class LeaderboardService {

  /** BR-05 */
  private static final int TOP = 100;

  private final LeaderboardRepository repository;
  private final CityApi cities;
  private final FileStorage storage;
  private final Clock clock;

  /**
   * @param cityId thành phố đang xem; {@code null} lấy thành phố chính trong hồ sơ
   * @param seasonId mùa đang chọn; {@code null} hoặc không thuộc thành phố thì lấy mùa mới nhất đã
   *     bắt đầu (mùa đang diễn ra nếu có)
   */
  @Transactional(readOnly = true)
  public LeaderboardResponse leaderboard(long userId, Long cityId, Long seasonId) {
    Instant now = Instant.now(clock);
    List<CitySummary> all = cities.list();
    long city =
        all.stream()
            .map(CitySummary::id)
            .filter(id -> id.equals(cityId))
            .findFirst()
            .orElseGet(() -> repository.mainCity(userId).orElse(all.getFirst().id()));
    List<SeasonRow> seasons = repository.seasons(city, now);
    SeasonRow season =
        seasons.stream()
            .filter(s -> seasonId != null && s.id() == seasonId)
            .findFirst()
            .orElseGet(() -> seasons.isEmpty() ? null : seasons.getFirst());

    boolean ended = season != null && now.isAfter(season.endAt().plusSeconds(1));
    List<RankRow> rows =
        season == null
            ? List.of()
            : season.finalized()
                ? repository.snapshot(city, season.id())
                // mùa đang chạy ẩn nhóm ngay khi giải tán; mùa đã hết giữ nhóm còn lúc kết thúc
                : repository.live(city, season.id(), ended ? season.endAt() : now);
    // BR-08: chưa có nhóm thì không có thanh ghim
    LeaderboardEntry mine =
        repository
            .myGroup(userId, city)
            .map(
                g ->
                    rows.stream()
                        .filter(r -> r.groupId() == g.groupId())
                        .findFirst()
                        .map(this::entry)
                        .orElseGet(
                            () ->
                                new LeaderboardEntry(
                                    null, g.groupId(), g.name(), url(g.avatarKey()), 0)))
            .orElse(null);
    return new LeaderboardResponse(
        city,
        all.stream().map(c -> new LeaderboardOption(c.id(), c.name())).toList(),
        season == null ? null : season.id(),
        seasons.stream().map(s -> new LeaderboardOption(s.id(), s.name())).toList(),
        ended && !season.finalized(),
        rows.stream().limit(TOP).map(this::entry).toList(),
        mine);
  }

  private LeaderboardEntry entry(RankRow r) {
    return new LeaderboardEntry(r.rank(), r.groupId(), r.name(), url(r.avatarKey()), r.points());
  }

  private String url(String key) {
    return key == null ? null : storage.publicUrl(key).orElse(null);
  }
}
