package vn.gotogether.moderation.service;

import java.text.Normalizer;
import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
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
import vn.gotogether.shared.storage.ImageFormat;

/** APP-43 Báo cáo sự cố và Hỗ trợ: gửi báo cáo, xem báo cáo của mình. */
@Service
@RequiredArgsConstructor
public class SupportReportService {

  static final int DESCRIPTION_MIN = 10;
  static final int DESCRIPTION_MAX = 500;
  private static final Duration LIMIT_WINDOW = Duration.ofHours(24);

  private final SupportReportRepository repository;
  private final SystemParameterApi parameters;
  private final ReportPhotoStore photos;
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
    String description = checkDescription(form.description());
    List<MultipartFile> files = form.photos() == null ? List.of() : form.photos();
    List<ImageFormat> formats = ReportPhotoStore.check(files);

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
    photos.save(id, files, formats, now);
    return id;
  }

  /** V-02, V-03 của APP-43; dùng chung cho yêu cầu gỡ ảnh ở ADM-24. */
  static String checkDescription(String raw) {
    String description = raw == null ? "" : Normalizer.normalize(raw.strip(), Normalizer.Form.NFC);
    int length = description.codePointCount(0, description.length());
    if (length < DESCRIPTION_MIN) {
      throw new BusinessException(MsgCode.MSG_43_07);
    }
    if (length > DESCRIPTION_MAX) {
      throw new BusinessException(MsgCode.MSG_43_08);
    }
    return description;
  }

  private static String cut(String text, int max) {
    if (text == null || text.isBlank()) {
      return null;
    }
    String value = text.strip();
    return value.substring(0, Math.min(value.length(), max));
  }
}
