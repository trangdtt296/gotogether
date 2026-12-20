package vn.gotogether.leaderboard.service;

import java.time.Instant;
import java.util.List;
import vn.gotogether.leaderboard.repository.LeaderboardRepository;
import vn.gotogether.leaderboard.repository.LeaderboardRepository.RankRow;
import vn.gotogether.leaderboard.repository.LeaderboardRepository.SeasonRow;

/** Bảng của một mùa, dùng chung cho APP-27, APP-28, ADM-27 (BR-03 của ADM-27). */
final class SeasonRanking {

  private SeasonRanking() {}

  /**
   * Mùa đã chốt đọc bảng chốt; mùa đang chạy ẩn nhóm ngay khi giải tán; mùa đã hết giữ nhóm còn lúc
   * kết thúc.
   */
  static List<RankRow> rows(
      LeaderboardRepository repository, long cityId, SeasonRow season, Instant now) {
    return season.finalized()
        ? repository.snapshot(cityId, season.id())
        : repository.live(cityId, season.id(), season.ended(now) ? season.endAt() : now);
  }
}
