package vn.gotogether.stamps;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyLong;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import java.time.Clock;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.List;
import org.junit.jupiter.api.Test;
import vn.gotogether.leaderboard.api.SeasonRankApi;
import vn.gotogether.leaderboard.repository.LeaderboardRepository;
import vn.gotogether.leaderboard.repository.LeaderboardRepository.RankRow;
import vn.gotogether.leaderboard.repository.LeaderboardRepository.SeasonRow;

/** APP-25 BR-04: nhóm đạt điểm cao nhất mà người dùng đã tham gia; mùa đã chốt đọc bảng chốt. */
class SeasonRankApiTest {

  private static final Instant NOW = Instant.parse("2027-03-01T03:00:00Z");

  LeaderboardRepository repository = mock(LeaderboardRepository.class);
  SeasonRankApi api = new SeasonRankApi(repository, Clock.fixed(NOW, ZoneOffset.UTC));

  @Test
  void AT_05_APP25_picksTheBestRankedGroupTheUserJoinedEvenIfTheyLeft() {
    when(repository.seasons(2L, NOW))
        .thenReturn(List.of(new SeasonRow(5, "Mùa 3", NOW.plusSeconds(86_400), false)));
    when(repository.live(2L, 5L, NOW))
        .thenReturn(
            List.of(
                new RankRow(5, 7, "Nhóm X", null, 80),
                new RankRow(9, 8, "Nhóm Y", null, 40),
                new RankRow(1, 99, "Nhóm khác", null, 200)));

    var best = api.bestGroup(2L, 5L, List.of(7L, 8L)).orElseThrow();

    assertThat(best.name()).isEqualTo("Nhóm X");
    assertThat(best.rank()).isEqualTo(5);
  }

  @Test
  void AT_06_APP25_finalizedSeasonReadsTheSnapshotSoDissolvedGroupKeepsItsRank() {
    when(repository.seasons(2L, NOW))
        .thenReturn(List.of(new SeasonRow(5, "Mùa 3", NOW.minusSeconds(86_400), true)));
    when(repository.snapshot(2L, 5L)).thenReturn(List.of(new RankRow(3, 7, "Nhóm X", null, 80)));

    var best = api.bestGroup(2L, 5L, List.of(7L)).orElseThrow();

    assertThat(best.rank()).isEqualTo(3);
    verify(repository, never()).live(anyLong(), anyLong(), any());
  }

  @Test
  void noGroupInTheRankingGivesEmpty() {
    when(repository.seasons(2L, NOW))
        .thenReturn(List.of(new SeasonRow(5, "Mùa 3", NOW.minusSeconds(86_400), true)));
    when(repository.snapshot(2L, 5L)).thenReturn(List.of());

    assertThat(api.bestGroup(2L, 5L, List.of(7L))).isEmpty();
    assertThat(api.bestGroup(2L, 5L, List.of())).isEmpty();
  }
}
