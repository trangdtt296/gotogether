package vn.gotogether.stamps.service;

import java.time.Clock;
import java.time.Instant;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.notifications.api.NotificationApi;
import vn.gotogether.notifications.api.NotificationApi.Category;
import vn.gotogether.notifications.api.NotificationApi.Message;
import vn.gotogether.proposals.api.ProposalApi;
import vn.gotogether.shared.analytics.ServerEvents;
import vn.gotogether.stamps.repository.BadgeRepository;
import vn.gotogether.stamps.repository.BadgeRepository.BadgeRow;
import vn.gotogether.stamps.repository.BadgeRepository.CityCount;
import vn.gotogether.stamps.repository.BadgeRepository.SeasonCoverage;
import vn.gotogether.stamps.repository.BadgeRepository.StampTotals;

/** Xét và trao huy hiệu (APP-26 BR-02). Huy hiệu đã trao không bao giờ thu hồi. */
@Service
@RequiredArgsConstructor
public class BadgeService {

  private final BadgeRepository repository;
  private final ProposalApi proposals;
  private final NotificationApi notifications;
  private final Clock clock;

  /** Tiến độ của một huy hiệu; {@code earned} theo điều kiện hiện tại. */
  public record Progress(BadgeRow badge, int current, int target) {
    public boolean met() {
      return target > 0 && current >= target;
    }
  }

  /** Số liệu cá nhân dùng cho cả 4 ô số và việc xét huy hiệu. */
  public record Metrics(
      StampTotals totals,
      List<CityCount> cities,
      int approvedProposals,
      int weekStreak,
      SeasonCoverage season) {}

  @Transactional(readOnly = true)
  public Metrics metrics(long userId) {
    return new Metrics(
        repository.totals(userId),
        repository.cityCounts(userId),
        proposals.countApproved(userId),
        repository.longestWeekStreak(userId),
        repository.bestSeasonCoverage(userId));
  }

  /** Tiến độ các huy hiệu hiện ở Bộ sưu tập của người dùng. */
  public List<Progress> visibleProgress(long userId, Metrics m) {
    return progress(repository.visibleBadges(userId), m);
  }

  private static List<Progress> progress(List<BadgeRow> badges, Metrics m) {
    return badges.stream().map(b -> progressOf(b, m)).toList();
  }

  private static Progress progressOf(BadgeRow b, Metrics m) {
    int t = b.threshold();
    return switch (b.ruleType()) {
      case "STAMP_COUNT" -> new Progress(b, m.totals().stamps(), t);
      case "RARE_STAMP_COUNT" -> new Progress(b, m.totals().rare(), t);
      case "HARD_STAMP_COUNT" -> new Progress(b, m.totals().hard(), t);
      case "CITY_COUNT" -> new Progress(b, m.cities().size(), t);
      case "APPROVED_PROPOSALS" -> new Progress(b, m.approvedProposals(), t);
      case "CONSECUTIVE_WEEKS" -> new Progress(b, m.weekStreak(), t);
      // QĐ-74: theo số tuần thật của mùa, không dùng ngưỡng cố định 12
      case "FULL_SEASON_WEEKS" ->
          m.season() == null
              ? new Progress(b, 0, 1)
              : new Progress(b, m.season().coveredWeeks(), Math.max(m.season().totalWeeks(), 1));
      default -> new Progress(b, 0, Math.max(t, 1));
    };
  }

  /**
   * Trao các huy hiệu người dùng vừa đủ điều kiện. Huy hiệu mới nhận thì gửi MSG-26-01.
   *
   * @return huy hiệu mới nhận lần này
   */
  @Transactional
  public List<BadgeRow> evaluate(long userId) {
    Instant now = Instant.now(clock);
    Map<Long, Instant> had = repository.awarded(userId);
    List<BadgeRow> fresh = new ArrayList<>();
    for (Progress p : progress(repository.enabledBadges(), metrics(userId))) {
      if (p.met()
          && !had.containsKey(p.badge().id())
          && repository.award(userId, p.badge().id(), now)) {
        fresh.add(p.badge());
        // APP-26 mục 12: mã huy hiệu
        ServerEvents.record("badge_earned", "badge", p.badge().code());
        notifications.send(
            userId,
            Category.PROPOSAL_BADGE_VOUCHER,
            new Message("MSG-26-01", Map.of("tên", p.badge().name())),
            "/me/collection");
      }
    }
    return fresh;
  }
}
