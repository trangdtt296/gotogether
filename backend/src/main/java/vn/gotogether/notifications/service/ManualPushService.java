package vn.gotogether.notifications.service;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import lombok.RequiredArgsConstructor;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.PageRequest;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.notifications.domain.Audience;
import vn.gotogether.notifications.dto.request.ManualPushRequest;
import vn.gotogether.notifications.dto.response.ManualPushPreview;
import vn.gotogether.notifications.dto.response.ManualPushRow;
import vn.gotogether.notifications.repository.ManualPushRepository;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.shared.audit.AdminAuditLogger;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.shared.error.NotFoundException;
import vn.gotogether.shared.web.PageResponse;

/**
 * ADM-21 Gửi thông báo thủ công. Gửi ngay, không hẹn giờ (BR-06): lưu vào hộp thông báo trong một
 * giao dịch, gửi đẩy ở nền sau khi commit ({@link ManualPushDispatcher}).
 */
@Service
@RequiredArgsConstructor
public class ManualPushService {

  /** Loại của thông báo thủ công ở APP-39; app dùng để hiện thêm tiêu đề. */
  static final String TYPE = "MANUAL";

  static final int TITLE_MAX = 50;
  static final int BODY_MAX = 150;

  /** BR-03: "mỗi tuần" là 7 ngày gần nhất, vì mỗi thành phố có tuần chơi riêng (QĐ-75). */
  private static final Duration WEEK = Duration.ofDays(7);

  /** Còn "đang gửi" quá lâu nghĩa là máy chủ đã tắt giữa chừng. */
  private static final Duration STALLED = Duration.ofMinutes(30);

  private static final int PAGE_SIZE_MAX = 100;

  private final ManualPushRepository repository;
  private final QuietHours quietHours;
  private final SystemParameterApi params;
  private final AdminAuditLogger audit;
  private final ApplicationEventPublisher events;
  private final Clock clock;

  public record Actor(String accountId, String role, String ipAddress) {}

  /** Phát sau khi lưu xong một lần gửi. */
  record ManualPushCreated(long campaignId, String route) {}

  /** AC-01: kiểm tra và đếm người nhận cho MSG-A21-01, chưa gửi. */
  @Transactional(readOnly = true)
  public ManualPushPreview preview(ManualPushRequest request) {
    ManualPushRequest body = check(request);
    return repository.preview(body, Instant.now(clock).minus(WEEK), limit());
  }

  /** AC-01: gửi ngay. Bấm lại cùng {@code clientRequestId} (mạng chập chờn) thì không gửi thêm. */
  @Transactional
  public void send(ManualPushRequest request, Actor actor) {
    repository.lockSending();
    if (repository.findByClientRequest(request.clientRequestId()).isPresent()) {
      return;
    }
    ManualPushRequest body = check(request);
    Instant now = Instant.now(clock);
    long id = repository.addCampaign(body, now, actor.accountId());
    int recipients = repository.addNotifications(id, TYPE, body, now, now.minus(WEEK), limit());
    audit.logChange(
        actor.accountId(),
        actor.role(),
        actor.ipAddress(),
        "NOTIFICATION_SEND",
        "NOTIFICATION_CAMPAIGN",
        String.valueOf(id),
        null,
        body.title() + " | " + body.body(),
        recipients + " người nhận");
    events.publishEvent(new ManualPushCreated(id, body.target().getRoute()));
  }

  /** Luồng chính 4, mới nhất trước. */
  @Transactional(readOnly = true)
  public PageResponse<ManualPushRow> history(int page, int size) {
    PageRequest request = PageRequest.of(Math.max(page, 1) - 1, Math.clamp(size, 1, PAGE_SIZE_MAX));
    return PageResponse.of(
        new PageImpl<>(
            repository.history(
                request.getPageSize(), request.getOffset(), Instant.now(clock).minus(STALLED)),
            request,
            repository.countHistory()));
  }

  private int limit() {
    return params.getInt(ParamKey.SYSTEM_MANUAL_PUSH_PER_WEEK);
  }

  /** V-01, V-02. Trả yêu cầu đã bỏ khoảng trắng hai đầu. */
  private ManualPushRequest check(ManualPushRequest r) {
    String title = r.title() == null ? "" : r.title().strip();
    String body = r.body() == null ? "" : r.body().strip();
    if (title.isEmpty()
        || title.length() > TITLE_MAX
        || body.isEmpty()
        || body.length() > BODY_MAX) {
      throw new BusinessException(MsgCode.MSG_A21_02);
    }
    if (r.audience() == Audience.CITY
        && (r.cityId() == null || !repository.cityExists(r.cityId()))) {
      throw new NotFoundException("Không có thành phố này");
    }
    // BR-02, AT-02
    if (quietHours.active()) {
      throw new BusinessException(MsgCode.MSG_A21_03, HttpStatus.CONFLICT);
    }
    return new ManualPushRequest(
        r.clientRequestId(), r.audience(), r.cityId(), r.category(), title, body, r.target());
  }
}
