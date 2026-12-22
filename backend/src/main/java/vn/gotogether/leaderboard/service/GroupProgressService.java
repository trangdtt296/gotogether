package vn.gotogether.leaderboard.service;

import java.time.Clock;
import java.time.Instant;
import java.util.Collection;
import java.util.List;
import java.util.Map;
import java.util.function.Function;
import java.util.stream.Collectors;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.leaderboard.api.GroupProgressApi;
import vn.gotogether.leaderboard.repository.GroupProgressRepository;
import vn.gotogether.leaderboard.repository.GroupProgressRepository.CurrentWeek;
import vn.gotogether.leaderboard.repository.GroupProgressRepository.Standing;

/** Số liệu mùa đang chạy của nhóm, theo giờ máy chủ. */
@Service
@RequiredArgsConstructor
class GroupProgressService implements GroupProgressApi {

  private final GroupProgressRepository repository;
  private final Clock clock;

  @Override
  @Transactional(readOnly = true)
  public Map<Long, GroupProgress> currentProgress(Collection<Long> groupIds) {
    if (groupIds.isEmpty()) {
      return Map.of();
    }
    List<Long> ids = List.copyOf(groupIds);
    // Mỗi thành phố một mùa (QĐ-77); ngoài mùa: tiến độ 0, điểm 0, chưa xếp hạng
    var weeks = repository.currentWeeks(Instant.now(clock), ids);
    Map<Long, Integer> done =
        weeks.isEmpty()
            ? Map.of()
            : repository.weekCompletedCounts(
                weeks.values().stream().map(CurrentWeek::seasonWeekId).distinct().toList(), ids);
    Map<Long, Standing> standings =
        weeks.isEmpty()
            ? Map.of()
            : repository.standings(
                weeks.values().stream().map(CurrentWeek::seasonId).distinct().toList(), ids);
    Map<Long, Instant> last = repository.lastCompletedAt(ids);
    return ids.stream()
        .collect(
            Collectors.toMap(
                Function.identity(),
                id -> {
                  Standing s = standings.get(id);
                  return new GroupProgress(
                      done.getOrDefault(id, 0),
                      s == null ? 0 : s.points(),
                      s == null ? null : s.rank(),
                      last.get(id));
                }));
  }
}
