package vn.gotogether.moderation.service;

import java.io.IOException;
import java.io.InputStream;
import java.io.UncheckedIOException;
import java.time.Clock;
import java.time.Instant;
import java.time.YearMonth;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Component;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;
import org.springframework.web.multipart.MultipartFile;
import vn.gotogether.moderation.repository.SupportReportRepository;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.shared.storage.FileStorage;
import vn.gotogether.shared.storage.ImageFormat;

/** Ảnh đính kèm của báo cáo (APP-43 BR-03) và yêu cầu gỡ ảnh từ trang công khai (ADM-24 A1). */
@Component
@RequiredArgsConstructor
class ReportPhotoStore {

  private static final int MAX_PHOTOS = 3;
  private static final long MAX_PHOTO_BYTES = 10L * 1024 * 1024;
  private static final DateTimeFormatter KEY_MONTH = DateTimeFormatter.ofPattern("yyyy/MM");

  private final SupportReportRepository repository;
  private final FileStorage storage;
  private final Clock clock;

  /** V-04 của APP-43: JPG hoặc PNG, nhận biết theo nội dung file. */
  static List<ImageFormat> check(List<MultipartFile> files) {
    if (files.size() > MAX_PHOTOS) {
      throw new BusinessException(MsgCode.MSG_43_05);
    }
    return files.stream()
        .map(
            f ->
                ImageFormat.detect(f)
                    .filter(t -> t != ImageFormat.HEIC && f.getSize() <= MAX_PHOTO_BYTES)
                    .orElseThrow(() -> new BusinessException(MsgCode.MSG_43_05)))
        .toList();
  }

  /** Gọi trong giao dịch; giao dịch hủy thì file đã lưu cũng bị xóa. */
  void save(long itemId, List<MultipartFile> files, List<ImageFormat> formats, Instant now) {
    List<String> saved = new ArrayList<>();
    deleteOnRollback(saved);
    for (int i = 0; i < files.size(); i++) {
      ImageFormat format = formats.get(i);
      String key = key(now, format);
      saved.add(key);
      try (InputStream in = files.get(i).getInputStream()) {
        storage.save(key, in, files.get(i).getSize(), format.contentType());
      } catch (IOException e) {
        throw new UncheckedIOException(e);
      }
      repository.addAttachment(itemId, key, i);
    }
  }

  private void deleteOnRollback(List<String> keys) {
    TransactionSynchronizationManager.registerSynchronization(
        new TransactionSynchronization() {
          @Override
          public void afterCompletion(int status) {
            if (status == STATUS_ROLLED_BACK) {
              SupportPhotoCleaner.delete(storage, keys);
            }
          }
        });
  }

  private String key(Instant now, ImageFormat format) {
    return "support-reports/"
        + YearMonth.from(now.atZone(clock.getZone())).format(KEY_MONTH)
        + "/"
        + UUID.randomUUID().toString().replace("-", "")
        + "."
        + format.extension();
  }
}
