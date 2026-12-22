package vn.gotogether.users.service;

import java.util.HashSet;
import java.util.List;
import java.util.Set;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Component;
import vn.gotogether.shared.maintenance.DueDataCleaner;
import vn.gotogether.shared.maintenance.DueDataKind;

/**
 * ADM-22 BR-06 (1), QĐ-82: xóa vĩnh viễn tài khoản đã chờ xóa đủ 30 ngày khi admin bấm “Dọn dữ
 * liệu”. Mỗi tài khoản một giao dịch: lỗi ở một tài khoản không chặn các tài khoản khác.
 */
@Slf4j
@Component
@RequiredArgsConstructor
class AccountPurgeCleaner implements DueDataCleaner {

  private final AccountPurgeService purges;

  @Override
  public DueDataKind kind() {
    return DueDataKind.ACCOUNTS;
  }

  @Override
  public long countDue() {
    return purges.countDue();
  }

  @Override
  public long cleanDue() {
    long purged = 0;
    Set<Long> failed = new HashSet<>();
    while (true) {
      List<Long> batch = purges.dueRequests().stream().filter(id -> !failed.contains(id)).toList();
      if (batch.isEmpty()) {
        return purged;
      }
      for (long requestId : batch) {
        try {
          if (purges.purge(requestId)) {
            purged++;
          }
        } catch (RuntimeException e) {
          failed.add(requestId);
          log.error("Xóa vĩnh viễn theo yêu cầu xóa {} lỗi", requestId, e);
        }
      }
      if (batch.stream().allMatch(failed::contains)) {
        return purged;
      }
    }
  }
}
