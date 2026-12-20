package vn.gotogether.leaderboard.service;

import java.time.Clock;
import java.time.Instant;
import java.util.List;
import java.util.Map;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.cities.api.CityApi;
import vn.gotogether.cities.api.CityApi.CitySummary;
import vn.gotogether.leaderboard.dto.response.AdminLeaderboardResponse;
import vn.gotogether.leaderboard.dto.response.AdminLeaderboardResponse.AdminLeaderboardCity;
import vn.gotogether.leaderboard.dto.response.AdminLeaderboardResponse.AdminLeaderboardEntry;
import vn.gotogether.leaderboard.dto.response.AdminLeaderboardResponse.AdminLeaderboardMember;
import vn.gotogether.leaderboard.dto.response.AdminLeaderboardResponse.AdminLeaderboardSeason;
import vn.gotogether.leaderboard.repository.LeaderboardRepository;
import vn.gotogether.leaderboard.repository.LeaderboardRepository.MemberRow;
import vn.gotogether.leaderboard.repository.LeaderboardRepository.RankRow;
import vn.gotogether.leaderboard.repository.LeaderboardRepository.SeasonRow;

/** ADM-27 Bảng xếp hạng: chỉ xem. */
@Service
@RequiredArgsConstructor
public class AdminLeaderboardService {

  private static final int MAX_PAGE_SIZE = 100;

  private final LeaderboardRepository repository;
  private final CityApi cities;
  private final Clock clock;

  /**
   * @param cityId {@code null} hoặc không tồn tại thì chọn thành phố có mùa đang chạy
   * @param seasonId {@code null} hoặc không thuộc thành phố thì chọn theo BR-02
   */
  @Transactional(readOnly = true)
  public AdminLeaderboardResponse leaderboard(Long cityId, Long seasonId, int page, int size) {
    Instant now = Instant.now(clock);
    int pageSize = Math.clamp(size, 1, MAX_PAGE_SIZE);
    int pageNo = Math.max(page, 1);
    List<CitySummary> all = cities.list();
    Long city =
        all.stream()
            .map(CitySummary::id)
            .filter(id -> id.equals(cityId))
            .findFirst()
            .orElseGet(() -> defaultCity(all, now));
    // BR-01: mùa đã bắt đầu, tức Đang chạy hoặc Đã kết thúc; mới nhất đứng đầu
    List<SeasonRow> seasons = city == null ? List.of() : repository.seasons(city, now);
    // BR-02: mùa đang chạy, không có thì mùa kết thúc gần nhất đều là mùa đầu danh sách
    SeasonRow season =
        seasons.stream()
            .filter(s -> seasonId != null && s.id() == seasonId)
            .findFirst()
            .orElseGet(() -> seasons.isEmpty() ? null : seasons.getFirst());

    List<RankRow> rows =
        season == null ? List.of() : SeasonRanking.rows(repository, city, season, now);
    // BR-05: thấy mọi nhóm, phân trang
    List<RankRow> slice =
        rows.stream().skip((long) (pageNo - 1) * pageSize).limit(pageSize).toList();
    // BR-08: mùa đang chạy là thành viên hiện tại, mùa đã kết thúc là thành viên lúc kết thúc
    boolean running = season != null && !season.ended(now);
    Map<Long, List<MemberRow>> members =
        season == null
            ? Map.of()
            : repository.members(
                slice.stream().map(RankRow::groupId).toList(),
                season.ended(now) ? season.endAt() : null);

    return new AdminLeaderboardResponse(
        city,
        all.stream().map(c -> new AdminLeaderboardCity(c.id(), c.name())).toList(),
        season == null ? null : season.id(),
        seasons.stream()
            .map(s -> new AdminLeaderboardSeason(s.id(), s.name(), !s.ended(now)))
            .toList(),
        season != null && season.ended(now) && !season.finalized(),
        slice.stream()
            .map(r -> entry(r, members.getOrDefault(r.groupId(), List.of()), running))
            .toList(),
        pageNo,
        pageSize,
        rows.size());
  }

  /** Luồng chính 1: thành phố đầu tiên có mùa đang chạy; không có thì có mùa để xem. */
  private Long defaultCity(List<CitySummary> all, Instant now) {
    Long withSeason = null;
    for (CitySummary c : all) {
      List<SeasonRow> seasons = repository.seasons(c.id(), now);
      if (seasons.stream().anyMatch(s -> !s.ended(now))) {
        return c.id();
      }
      if (withSeason == null && !seasons.isEmpty()) {
        withSeason = c.id();
      }
    }
    if (withSeason != null) {
      return withSeason;
    }
    return all.isEmpty() ? null : all.getFirst().id();
  }

  /** BR-08: chỉ mùa đang chạy đánh dấu trưởng nhóm, vì không lưu lịch sử đổi trưởng nhóm. */
  private static AdminLeaderboardEntry entry(RankRow r, List<MemberRow> members, boolean running) {
    return new AdminLeaderboardEntry(
        r.rank(),
        r.groupId(),
        r.name(),
        r.points(),
        members.stream()
            .map(m -> new AdminLeaderboardMember(m.name(), running && m.leader()))
            .toList());
  }
}
