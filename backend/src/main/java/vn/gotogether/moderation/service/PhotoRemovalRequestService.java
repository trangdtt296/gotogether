package vn.gotogether.moderation.service;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.List;
import java.util.Locale;
import java.util.regex.Pattern;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;
import vn.gotogether.moderation.domain.ReportDeadline;
import vn.gotogether.moderation.dto.request.PhotoRemovalForm;
import vn.gotogether.moderation.repository.PhotoRemovalRequestRepository;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.shared.storage.ImageFormat;

/**
 * Yêu cầu gỡ ảnh có mặt mình từ trang công khai (ADM-24 A1), vào hàng chờ gỡ ảnh của ADM-15. Người
 * gửi có thể không có tài khoản, nên không gắn với tài khoản nào dù trùng email.
 */
@Service
@RequiredArgsConstructor
public class PhotoRemovalRequestService {

  private static final int EMAIL_MAX = 254;
  // QĐ-43: mọi email dạng ten@tenmien.duoi
  private static final Pattern EMAIL = Pattern.compile("[^\\s@]+@[^\\s@.]+(\\.[^\\s@.]+)+");
  private static final Duration LIMIT_WINDOW = Duration.ofHours(24);

  private final PhotoRemovalRequestRepository repository;
  private final ReportPhotoStore photos;
  private final SystemParameterApi parameters;
  private final Clock clock;

  @Transactional
  public void submit(PhotoRemovalForm form, String ipAddress) {
    String email = form.email() == null ? "" : form.email().strip().toLowerCase(Locale.ROOT);
    // V-01, V-03, V-04
    if (email.length() > EMAIL_MAX || !EMAIL.matcher(email).matches()) {
      throw new BusinessException(MsgCode.MSG_48_02);
    }
    String description = SupportReportService.checkDescription(form.description());
    List<MultipartFile> files = form.photos() == null ? List.of() : form.photos();
    List<ImageFormat> formats = ReportPhotoStore.check(files);

    repository.lockSubmissions();
    if (repository.exists(form.requestId())) {
      return;
    }
    // BR-06
    Instant now = Instant.now(clock);
    Instant since = now.minus(LIMIT_WINDOW);
    if (repository.countByEmail(email, since)
            >= parameters.getInt(ParamKey.COMMUNITY_REPORTS_PER_24H)
        || repository.countByIp(ipAddress, since)
            >= parameters.getInt(ParamKey.COMMUNITY_WEB_PHOTO_REMOVAL_IP_PER_24H)) {
      throw new BusinessException(MsgCode.MSG_A24_05, HttpStatus.TOO_MANY_REQUESTS);
    }
    long id =
        repository.insert(
            form.requestId(),
            email,
            ipAddress,
            description,
            now,
            ReportDeadline.ofPhotoRemoval(now));
    photos.save(id, files, formats, now);
  }
}
