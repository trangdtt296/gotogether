package vn.gotogether.moderation.service;

import java.io.IOException;
import java.io.InputStream;
import java.io.UncheckedIOException;
import java.text.Normalizer;
import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.YearMonth;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;
import org.springframework.web.multipart.MultipartFile;
import vn.gotogether.moderation.domain.ReportCategory;
import vn.gotogether.moderation.domain.ReportDeadline;
import vn.gotogether.moderation.dto.request.SupportReportForm;
import vn.gotogether.moderation.dto.response.MySupportReports;
import vn.gotogether.moderation.repository.SupportReportRepository;
import vn.gotogether.moderation.repository.SupportReportRepository.NewReport;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.shared.storage.FileStorage;
import vn.gotogether.shared.storage.ImageFormat;

/** APP-43 Báo cáo sự cố và Hỗ trợ: gửi báo cáo, xem báo cáo của mình. */
@Service
@RequiredArgsConstructor
public class SupportReportService {

  static final int DESCRIPTION_MIN = 10;
  static final int DESCRIPTION_MAX = 500;
  static final int MAX_PHOTOS = 3;
  static final long MAX_PHOTO_BYTES = 10L * 1024 * 1024;
  private static final Duration LIMIT_WINDOW = Duration.ofHours(24);
  private static final DateTimeFormatter KEY_MONTH = DateTimeFormatter.ofPattern("yyyy/MM");

  private final SupportReportRepository repository;
  private final SystemParameterApi parameters;
  private final FileStorage storage;
  private final Clock clock;

  /** BR-07: chỉ trả báo cáo của chính người gọi. */
  @Transactional(readOnly = true)
  public MySupportReports mine(long userId) {
    return new MySupportReports("GT-%06d".formatted(userId), repository.listMine(userId));
  }

  /** AC-04. Gửi lại cùng {@code requestId} trả về báo cáo đã tạo (E2). */
  @Transactional
  public long submit(long userId, SupportReportForm form) {
    // V-01
    ReportCategory category =
        ReportCategory.selectable(form.category())
            .orElseThrow(() -> new BusinessException(MsgCode.MSG_43_06));
    String description =
        form.description() == null
            ? ""
            : Normalizer.normalize(form.description().strip(), Normalizer.Form.NFC);
    int length = description.codePointCount(0, description.length());
    // V-02, V-03
    if (length < DESCRIPTION_MIN) {
      throw new BusinessException(MsgCode.MSG_43_07);
    }
    if (length > DESCRIPTION_MAX) {
      throw new BusinessException(MsgCode.MSG_43_08);
    }
    List<MultipartFile> files = form.photos() == null ? List.of() : form.photos();
    List<ImageFormat> formats = checkPhotos(files);

    repository.lockUser(userId);
    var existing = repository.findByClientRequest(userId, form.requestId());
    if (existing.isPresent()) {
      return existing.get();
    }
    // BR-06, V-05
    Instant now = Instant.now(clock);
    int limit = parameters.getInt(ParamKey.COMMUNITY_REPORTS_PER_24H);
    if (repository.countSince(userId, now.minus(LIMIT_WINDOW)) >= limit) {
      throw new BusinessException(MsgCode.MSG_43_09, HttpStatus.CONFLICT).param("số", limit);
    }
    long id =
        repository.insert(
            new NewReport(
                userId,
                form.requestId(),
                category.name(),
                description,
                cut(form.appVersion(), 20),
                cut(form.osVersion(), 50),
                cut(form.deviceModel(), 100),
                now,
                ReportDeadline.of(category, now)));
    List<String> saved = new ArrayList<>();
    deleteOnRollback(saved);
    for (int i = 0; i < files.size(); i++) {
      String key = photoKey(now, formats.get(i));
      saved.add(key);
      save(key, files.get(i), formats.get(i));
      repository.addAttachment(id, key, i);
    }
    return id;
  }

  // BR-03, V-04: JPG hoặc PNG, nhận biết theo nội dung file
  private static List<ImageFormat> checkPhotos(List<MultipartFile> files) {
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

  private void save(String key, MultipartFile file, ImageFormat format) {
    try (InputStream in = file.getInputStream()) {
      storage.save(key, in, file.getSize(), format.contentType());
    } catch (IOException e) {
      throw new UncheckedIOException(e);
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

  private String photoKey(Instant now, ImageFormat format) {
    return "support-reports/"
        + YearMonth.from(now.atZone(clock.getZone())).format(KEY_MONTH)
        + "/"
        + UUID.randomUUID().toString().replace("-", "")
        + "."
        + format.extension();
  }

  private static String cut(String text, int max) {
    if (text == null || text.isBlank()) {
      return null;
    }
    String value = text.strip();
    return value.substring(0, Math.min(value.length(), max));
  }
}
