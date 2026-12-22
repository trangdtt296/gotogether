package vn.gotogether.leaderboard.api;

import java.time.Instant;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.leaderboard.repository.LeaderboardSnapshotRepository;

/** Chốt bảng xếp hạng mùa (ADM-19 AC-02). */
@Service
@RequiredArgsConstructor
public class LeaderboardSnapshotApi {

  private final LeaderboardSnapshotRepository snapshots;

  /**
   * Ghi bảng cuối mùa của mọi thành phố theo thứ tự QĐ-59. Gọi đúng 1 lần cho mỗi mùa, trong giao
   * dịch chốt mùa; sau đó không đổi điểm, hạng (BR-03, AT-03).
   *
   * @param seasonEnd nhóm giải tán trước thời điểm này không có mặt trong bảng (APP-27 BR-10)
   * @return số nhóm được xếp hạng
   */
  @Transactional(propagation = Propagation.MANDATORY)
  public int finalizeSeason(long seasonId, Instant seasonEnd, Instant finalizedAt) {
    return snapshots.insertSnapshot(seasonId, seasonEnd, finalizedAt);
  }
}
