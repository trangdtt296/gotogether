package vn.gotogether.leaderboard.api;

import java.time.Instant;
import java.util.Collection;
import java.util.Map;

/** Tiến độ tuần, điểm và hạng mùa đang chạy của nhóm (BR-03, BR-04 của APP-11). */
public interface GroupProgressApi {

  /** Trả đủ một mục cho mỗi id; nhóm chưa có lượt nào thì điểm 0, hạng {@code null}. */
  Map<Long, GroupProgress> currentProgress(Collection<Long> groupIds);

  /**
   * @param weekCompletedCount số nhiệm vụ nhóm đã xong trong tuần chơi hiện tại
   * @param seasonPoints tổng điểm mùa đang chạy
   * @param rank hạng trong bảng xếp hạng thành phố; {@code null} là chưa xếp hạng (BR-04)
   * @param lastCompletedAt lượt hoàn thành gần nhất (BR-02); {@code null} khi chưa có
   */
  record GroupProgress(
      int weekCompletedCount, int seasonPoints, Integer rank, Instant lastCompletedAt) {}
}
