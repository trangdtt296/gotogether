package vn.gotogether.moderation.service;

import java.util.List;
import lombok.extern.slf4j.Slf4j;
import vn.gotogether.shared.storage.FileStorage;

/** Xóa ảnh báo cáo sau khi giao dịch kết thúc; lỗi chỉ ghi log. */
@Slf4j
final class SupportPhotoCleaner {

  private SupportPhotoCleaner() {}

  static void delete(FileStorage storage, List<String> keys) {
    for (String key : keys) {
      try {
        storage.delete(key);
      } catch (RuntimeException e) {
        log.warn("Không xóa được ảnh báo cáo {}", key, e);
      }
    }
  }
}
