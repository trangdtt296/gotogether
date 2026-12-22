package vn.gotogether.stamps.service;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.stamps.repository.BadgeRepository;
import vn.gotogether.users.api.ProfileStatsProvider;

/** Ô Tem và Huy hiệu ở tab Hồ sơ (APP-40 STT 3, AT-04), đếm giống Bộ sưu tập APP-26. */
@Service
@RequiredArgsConstructor
class StampProfileStats implements ProfileStatsProvider {

  private final BadgeService badges;
  private final BadgeRepository repository;

  @Override
  @Transactional
  public Stats stats(long userId) {
    // Trao huy hiệu còn sót trước khi đếm, như APP-26, để 2 màn luôn cùng số
    badges.evaluate(userId);
    var awarded = repository.awarded(userId);
    long earned =
        repository.enabledBadges().stream().filter(b -> awarded.containsKey(b.id())).count();
    return new Stats(repository.totals(userId).stamps(), (int) earned);
  }
}
