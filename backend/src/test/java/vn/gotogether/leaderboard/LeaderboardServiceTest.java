package vn.gotogether.leaderboard;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

import java.time.Clock;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.List;
import java.util.Optional;
import java.util.stream.IntStream;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import vn.gotogether.cities.api.CityApi;
import vn.gotogether.leaderboard.repository.LeaderboardRepository;
import vn.gotogether.leaderboard.repository.LeaderboardRepository.GroupRow;
import vn.gotogether.leaderboard.repository.LeaderboardRepository.RankRow;
import vn.gotogether.leaderboard.repository.LeaderboardRepository.SeasonRow;
import vn.gotogether.leaderboard.service.LeaderboardService;
import vn.gotogether.shared.storage.FileStorage;

class LeaderboardServiceTest {

  private static final Instant NOW = Instant.parse("2026-12-16T03:00:00Z");

  private final LeaderboardRepository repository = mock(LeaderboardRepository.class);
  private final CityApi cities = mock(CityApi.class);
  private final LeaderboardService service =
      new LeaderboardService(
          repository, cities, mock(FileStorage.class), Clock.fixed(NOW, ZoneOffset.UTC));

  @Test
  @DisplayName("BR-05 (APP-27): chỉ trả top 100, nhóm của người xem ngoài top vẫn có hạng")
  void topAndMine() {
    when(cities.list()).thenReturn(List.of(new CityApi.CitySummary(1, "HN", "Hà Nội", "HN")));
    when(repository.seasons(1, NOW))
        .thenReturn(List.of(new SeasonRow(5, "Mùa 1", NOW.plusSeconds(3600), false)));
    when(repository.live(any(Long.class), any(Long.class), any()))
        .thenReturn(
            IntStream.rangeClosed(1, 120)
                .mapToObj(i -> new RankRow(i, i, "Nhóm " + i, null, 200 - i))
                .toList());
    when(repository.myGroup(9, 1)).thenReturn(Optional.of(new GroupRow(110, "Nhóm 110", null)));

    var result = service.leaderboard(9, 1L, null);

    assertThat(result.entries()).hasSize(100);
    assertThat(result.mine().rank()).isEqualTo(110);
    assertThat(result.settling()).isFalse();
  }
}
