package vn.gotogether.leaderboard.api;

import java.time.Clock;
import java.time.Instant;
import java.util.Collection;
import java.util.Comparator;
import java.util.Optional;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.leaderboard.repository.LeaderboardRepository;
import vn.gotogether.leaderboard.repository.LeaderboardRepository.RankRow;

/** Hạng nhóm trong một mùa, cho module khác (poster cuối mùa APP-25 BR-04). */
@Service
@RequiredArgsConstructor
public class SeasonRankApi {

  private final LeaderboardRepository repository;
  private final Clock clock;

  /** Nhóm có hạng cao nhất trong số các nhóm cho trước. */
  public record BestGroup(long groupId, String name, int rank, int points) {}

  /**
   * Cùng nguồn với APP-27: mùa đã chốt đọc bảng chốt (nhóm đã giải tán lấy hạng ở bảng đã chốt),
   * mùa đang chạy đọc bảng trực tiếp. Không nhóm nào có mặt trong bảng thì rỗng.
   */
  @Transactional(readOnly = true)
  public Optional<BestGroup> bestGroup(long cityId, long seasonId, Collection<Long> groupIds) {
    if (groupIds.isEmpty()) {
      return Optional.empty();
    }
    Instant now = Instant.now(clock);
    return repository.seasons(cityId, now).stream()
        .filter(s -> s.id() == seasonId)
        .findFirst()
        .flatMap(
            season ->
                (season.finalized()
                        ? repository.snapshot(cityId, seasonId)
                        : repository.live(
                            cityId, seasonId, season.ended(now) ? season.endAt() : now))
                    .stream()
                        .filter(r -> groupIds.contains(r.groupId()))
                        .min(Comparator.comparingInt(RankRow::rank))
                        .map(r -> new BestGroup(r.groupId(), r.name(), r.rank(), r.points())));
  }
}
