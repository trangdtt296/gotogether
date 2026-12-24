package vn.gotogether.moderation.service;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.moderation.repository.PhotoRemovalRequestRepository;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.shared.maintenance.DueDataCleaner;
import vn.gotogether.shared.maintenance.DueDataKind;

/**
 * ADM-24 BR-04: xóa email và IP của yêu cầu gỡ ảnh đã xử lý xong khi quá {@code
 * system.data_retention_days} ngày; giữ nội dung để đối chiếu.
 */
@Component
@RequiredArgsConstructor
class PhotoRemovalContactCleaner implements DueDataCleaner {

  private final PhotoRemovalRequestRepository repository;
  private final SystemParameterApi parameters;

  @Override
  public DueDataKind kind() {
    return DueDataKind.LOGS;
  }

  @Override
  @Transactional(readOnly = true)
  public long countDue() {
    return repository.countDueContacts(days());
  }

  @Override
  @Transactional
  public long cleanDue() {
    return repository.clearDueContacts(days());
  }

  private int days() {
    return parameters.getInt(ParamKey.SYSTEM_DATA_RETENTION_DAYS);
  }
}
