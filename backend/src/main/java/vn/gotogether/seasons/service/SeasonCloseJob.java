package vn.gotogether.seasons.service;

import lombok.RequiredArgsConstructor;
import net.javacrumbs.shedlock.spring.annotation.SchedulerLock;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

/** ADM-19: chốt bảng xếp hạng và mở poster của các mùa đã kết thúc đủ 1 ngày. */
@Component
@RequiredArgsConstructor
class SeasonCloseJob {

  private final SeasonAdminService seasons;

  @Scheduled(cron = "0 */15 * * * *")
  @SchedulerLock(name = "season-close")
  void close() {
    seasons.closeEndedSeasons();
  }
}
