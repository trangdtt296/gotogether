package vn.gotogether.leaderboard.service;

import java.time.Clock;
import java.time.Instant;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.cities.api.CityApi;
import vn.gotogether.cities.api.CityApi.CitySummary;
import vn.gotogether.leaderboard.dto.response.GroupRankResponse;
import vn.gotogether.leaderboard.dto.response.GroupRankResponse.GroupRankWeek;
import vn.gotogether.leaderboard.dto.response.GroupRankResponse.ScoringRule;
import vn.gotogether.leaderboard.repository.LeaderboardRepository;
import vn.gotogether.leaderboard.repository.LeaderboardRepository.GroupInfo;
import vn.gotogether.leaderboard.repository.LeaderboardRepository.RankRow;
import vn.gotogether.leaderboard.repository.LeaderboardRepository.SeasonRow;
import vn.gotogether.leaderboard.repository.LeaderboardRepository.WeekPoints;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.shared.error.NotFoundException;
import vn.gotogether.shared.storage.FileStorage;

/** APP-28 Chi tiết hạng nhóm. */
@Service
@RequiredArgsConstructor
public class GroupRankService {

  private final LeaderboardRepository repository;
  private final CityApi cities;
  private final SystemParameterApi params;
  private final FileStorage storage;
  private final Clock clock;

  /**
   * @param seasonId mùa đang xem ở APP-27; {@code null} hoặc không thuộc thành phố của nhóm thì lấy
   *     mùa mới nhất đã bắt đầu
   */
  @Transactional(readOnly = true)
  public GroupRankResponse groupRank(long userId, long groupId, Long seasonId) {
    Instant now = Instant.now(clock);
    GroupInfo group = repository.group(groupId, userId).orElseThrow(GroupRankService::notFound);
    String city =
        cities.list().stream()
            .filter(c -> c.id() == group.cityId())
            .map(CitySummary::name)
            .findFirst()
            .orElse("");
    List<SeasonRow> seasons = repository.seasons(group.cityId(), now);
    SeasonRow season =
        seasons.stream()
            .filter(s -> seasonId != null && s.id() == seasonId)
            .findFirst()
            .orElseGet(() -> seasons.isEmpty() ? null : seasons.getFirst());

    // Cùng nguồn với APP-27 để hạng và điểm hai màn khớp nhau
    boolean ended = season != null && now.isAfter(season.endAt().plusSeconds(1));
    List<RankRow> rows =
        season == null
            ? List.of()
            : season.finalized()
                ? repository.snapshot(group.cityId(), season.id())
                : repository.live(group.cityId(), season.id(), ended ? season.endAt() : now);
    RankRow row = rows.stream().filter(r -> r.groupId() == groupId).findFirst().orElse(null);
    // Nhóm đã giải tán chỉ xem được khi còn tên trong bảng của mùa đó (APP-27 BR-10)
    if (row == null && !group.active()) {
      throw notFound();
    }

    List<WeekPoints> weeks =
        season == null ? List.of() : repository.weekPoints(season.id(), groupId);
    Integer current =
        weeks.stream()
            .filter(w -> !now.isBefore(w.startAt()) && now.isBefore(w.endAt().plusSeconds(1)))
            .map(WeekPoints::weekNo)
            .findFirst()
            .orElse(null);
    String avatarKey = group.avatarKey();
    return new GroupRankResponse(
        groupId,
        row == null ? group.name() : row.name(),
        avatarKey == null ? null : storage.publicUrl(avatarKey).orElse(null),
        group.memberCount(),
        city,
        season == null ? null : season.id(),
        season == null ? null : season.name(),
        row == null ? null : row.rank(),
        row == null ? 0 : row.points(),
        weeks.stream().mapToInt(WeekPoints::completions).sum(),
        group.mine(),
        current,
        // BR-02: tuần chưa tới để trống
        weeks.stream()
            .map(w -> new GroupRankWeek(w.weekNo(), now.isBefore(w.startAt()) ? null : w.points()))
            .toList(),
        new ScoringRule(
            params.getInt(ParamKey.MISSION_POINTS_EASY),
            params.getInt(ParamKey.MISSION_POINTS_MEDIUM),
            params.getInt(ParamKey.MISSION_POINTS_HARD)));
  }

  private static NotFoundException notFound() {
    return new NotFoundException("Không tìm thấy nhóm.");
  }
}
