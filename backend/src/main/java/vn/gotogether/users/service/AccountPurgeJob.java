package vn.gotogether.users.service;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import net.javacrumbs.shedlock.spring.annotation.SchedulerLock;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

/** Mỗi đêm xóa vĩnh viễn các tài khoản hết 30 ngày chờ xóa (APP-42 BR-11, KAN-21). */
@Slf4j
@Component
@RequiredArgsConstructor
class AccountPurgeJob {

  private final AccountPurgeService purges;

  @Scheduled(cron = "0 0 3 * * *", zone = "Asia/Ho_Chi_Minh")
  @SchedulerLock(name = "account-purge", lockAtMostFor = "PT30M")
  void purgeDue() {
    for (long requestId : purges.dueRequests()) {
      try {
        purges.purge(requestId);
      } catch (RuntimeException e) {
        // Một tài khoản lỗi không chặn các tài khoản khác; lần chạy sau thử lại
        log.error("Xóa vĩnh viễn theo yêu cầu xóa {} lỗi", requestId, e);
      }
    }
  }
}
