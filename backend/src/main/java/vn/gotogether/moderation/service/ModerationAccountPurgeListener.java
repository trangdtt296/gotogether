package vn.gotogether.moderation.service;

import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.context.event.EventListener;
import org.springframework.stereotype.Component;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;
import vn.gotogether.moderation.repository.SupportReportRepository;
import vn.gotogether.shared.storage.FileStorage;
import vn.gotogether.users.api.AccountPurged;

/**
 * Tài khoản xóa vĩnh viễn (APP-42 BR-03, APP-43 BR-10): xóa ảnh đính kèm, thông tin máy và liên kết
 * tới tài khoản; giữ danh mục và nội dung để đội vận hành xử lý tiếp.
 */
@Component
@RequiredArgsConstructor
class ModerationAccountPurgeListener {

  private final SupportReportRepository repository;
  private final FileStorage storage;

  @EventListener
  void onPurged(AccountPurged event) {
    List<String> photos = repository.deleteAttachments(event.userId());
    repository.anonymize(event.userId());
    if (photos.isEmpty()) {
      return;
    }
    TransactionSynchronizationManager.registerSynchronization(
        new TransactionSynchronization() {
          @Override
          public void afterCommit() {
            SupportPhotoCleaner.delete(storage, photos);
          }
        });
  }
}
