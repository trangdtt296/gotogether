package vn.gotogether.moderation.service;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;
import vn.gotogether.moderation.dto.response.DataExportRow;
import vn.gotogether.moderation.repository.DataExportRepository;
import vn.gotogether.moderation.service.ModerationReviewService.Actor;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.shared.audit.AdminAuditLogger;
import vn.gotogether.shared.config.AppProperties;
import vn.gotogether.shared.error.ApiException;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.ErrorCode;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.shared.error.NotFoundException;
import vn.gotogether.shared.mail.AppMailSender;
import vn.gotogether.shared.security.SecureTokens;
import vn.gotogether.shared.web.PageResponse;
import vn.gotogether.users.api.UserAdminApi;
import vn.gotogether.users.api.UserAdminApi.UserRecord;

/**
 * Tab "Yêu cầu bản sao dữ liệu" (ADM-16 luồng chính 4) và link tải bản sao dữ liệu (ADM-24 A2).
 *
 * <p>Tệp được dựng lúc người dùng bấm tải, không lưu trên máy chủ: không có bản sao dữ liệu cá nhân
 * nào phải dọn, và tài khoản bị xóa vĩnh viễn thì link hết dùng được ngay.
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class DataExportService {

  static final String MAIL_SUBJECT = "Bản sao dữ liệu GoTogether của bạn";

  private static final DateTimeFormatter TIME =
      DateTimeFormatter.ofPattern("HH:mm 'ngày' dd/MM/yyyy")
          .withZone(ZoneId.of("Asia/Ho_Chi_Minh"));

  private final DataExportRepository repository;
  private final DataExportFile file;
  private final UserAdminApi users;
  private final SystemParameterApi params;
  private final AppMailSender mailSender;
  private final AdminAuditLogger audit;
  private final AppProperties props;
  private final Clock clock;

  @Transactional(readOnly = true)
  public PageResponse<DataExportRow> search(boolean pendingOnly, int page, int size) {
    Instant now = Instant.now(clock);
    return AdminUserHistoryService.toPage(
        page, size, (p, n) -> repository.search(pendingOnly, now, p, n));
  }

  /** "Tạo tệp và gửi". Không gửi được email thì rollback, yêu cầu vẫn chờ (MSG-A16-07). */
  @Transactional
  public void send(long requestId, Actor actor) {
    Instant now = Instant.now(clock);
    Instant expiresAt =
        now.plus(Duration.ofDays(params.getInt(ParamKey.SYSTEM_DATA_EXPORT_LINK_DAYS)));
    String token = SecureTokens.newToken();
    long userId =
        repository
            .markSent(requestId, SecureTokens.hash(token), actor.adminId(), now, expiresAt)
            .orElseThrow(
                () -> new ApiException(ErrorCode.CONFLICT, "Yêu cầu này không còn chờ gửi."));
    UserRecord user = user(userId);
    // Dựng thử để chắc chắn tệp tạo được trước khi gửi link
    file.render(user, now);
    // ADM-16 BR-02
    audit.log(
        actor.id(),
        actor.role(),
        actor.ipAddress(),
        "USER_DATA_EXPORT_SEND",
        "APP_USER",
        String.valueOf(userId),
        "Yêu cầu #" + requestId);
    try {
      mailSender.send(user.email(), MAIL_SUBJECT, body(token, expiresAt));
    } catch (RuntimeException e) {
      // Không ghi địa chỉ email, link vào log
      log.warn(
          "Không gửi được bản sao dữ liệu theo yêu cầu #{}: {}",
          requestId,
          e.getClass().getSimpleName());
      throw new BusinessException(MsgCode.MSG_A16_07, HttpStatus.BAD_GATEWAY);
    }
  }

  /** ADM-24 BR-09: link sai, hết hạn hoặc tài khoản đã xóa đều báo như nhau. */
  @Transactional(readOnly = true)
  public String download(String token) {
    Instant now = Instant.now(clock);
    return repository
        .findByToken(SecureTokens.hash(token), now)
        .flatMap(users::find)
        .map(u -> file.render(u, now))
        .orElseThrow(() -> new BusinessException(MsgCode.MSG_A24_08, HttpStatus.GONE));
  }

  private UserRecord user(long userId) {
    return users
        .find(userId)
        .filter(u -> StringUtils.hasText(u.email()))
        .orElseThrow(() -> new NotFoundException("Người dùng không còn."));
  }

  /** Mã nằm sau dấu # nên không vào nhật ký truy cập của máy chủ web. */
  private String body(String token, Instant expiresAt) {
    String base =
        StringUtils.trimTrailingCharacter(props.adminAuth().webBaseUrl(), '/') + "/data-export#";
    return """
        Xin chào,

        Bản sao dữ liệu GoTogether bạn yêu cầu đã sẵn sàng. Bạn mở link dưới đây để tải:

        %s

        Link dùng được tới %s. Tệp có thông tin cá nhân của bạn, đừng chuyển tiếp email \
        này cho người khác.

        Nếu bạn không yêu cầu, hãy liên hệ hotro@gotogether.vn.

        GoTogether
        """
        .formatted(base + token, TIME.format(expiresAt));
  }
}
