package vn.gotogether.moderation.service;

import java.io.IOException;
import java.io.InputStream;
import java.io.UncheckedIOException;
import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.checkins.api.CompletionModerationApi;
import vn.gotogether.moderation.domain.ReportDeadline;
import vn.gotogether.moderation.dto.request.ModerationDecisionRequest;
import vn.gotogether.moderation.dto.request.ModerationDecisionRequest.Action;
import vn.gotogether.moderation.dto.response.ModerationItemDetail;
import vn.gotogether.moderation.dto.response.ModerationItemRow;
import vn.gotogether.moderation.dto.response.ModerationPendingCounts;
import vn.gotogether.moderation.dto.response.ReportedCompletion;
import vn.gotogether.moderation.repository.ModerationItemRepository;
import vn.gotogether.moderation.repository.ModerationItemRepository.Item;
import vn.gotogether.shared.analytics.ServerEvents;
import vn.gotogether.shared.audit.AdminAuditLogger;
import vn.gotogether.shared.error.ApiException;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.ErrorCode;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.shared.error.NotFoundException;
import vn.gotogether.shared.storage.FileStorage;
import vn.gotogether.shared.web.PageResponse;

/** ADM-15 Báo cáo vi phạm: hàng chờ, chi tiết và xử lý. */
@Service
@RequiredArgsConstructor
public class ModerationReviewService {

  private static final String PHOTO_REMOVAL = "PHOTO_REMOVAL";
  private static final int PAGE_SIZE_MAX = 100;
  private static final int COMPLETION_RESULTS = 20;
  private static final int HISTORY_SIZE = 10;

  /** Màn báo còn mở mỗi 30 giây; quá 2 phút không báo thì người khác xử lý được (E1). */
  static final Duration HOLD_TIMEOUT = Duration.ofMinutes(2);

  private final ModerationItemRepository repository;
  private final SupportReportReplyService replies;
  private final CompletionModerationApi completions;
  private final AccountLockService locks;
  private final AdminAuditLogger audit;
  private final FileStorage storage;
  private final Clock clock;

  /** Người thao tác, ghi vào nhật ký quản trị (ADM-25). */
  public record Actor(long adminId, String role, String ipAddress) {
    String id() {
      return String.valueOf(adminId);
    }
  }

  public record Photo(byte[] bytes, String contentType) {}

  @Transactional(readOnly = true)
  public ModerationPendingCounts pendingCounts() {
    return repository.pendingCounts();
  }

  @Transactional(readOnly = true)
  public PageResponse<ModerationItemRow> search(
      String queue, String status, long adminId, int page, int size) {
    int pageNo = Math.max(page, 1);
    int pageSize = Math.clamp(size, 1, PAGE_SIZE_MAX);
    Instant now = Instant.now(clock);
    long total = repository.count(queue, status);
    return new PageResponse<>(
        repository.search(
            queue,
            status,
            adminId,
            now,
            now.minus(HOLD_TIMEOUT),
            pageSize,
            (long) (pageNo - 1) * pageSize),
        pageNo,
        pageSize,
        total,
        (int) ((total + pageSize - 1) / pageSize));
  }

  /** Mở hoặc báo còn đang mở: giữ mục nếu chưa ai giữ, Mới thành Đang xử lý (BR-01, E1). */
  @Transactional
  public ModerationItemDetail open(long id, long adminId) {
    Instant now = Instant.now(clock);
    repository.hold(id, adminId, now, now.minus(HOLD_TIMEOUT));
    return detail(id, adminId);
  }

  @Transactional
  public void close(long id, long adminId) {
    repository.release(id, adminId);
  }

  @Transactional
  public ModerationItemDetail saveNote(long id, String note, Actor actor) {
    lockPending(id, actor);
    repository.saveNote(id, blankToNull(note), actor.id(), Instant.now(clock));
    return detail(id, actor.adminId());
  }

  @Transactional(readOnly = true)
  public List<ReportedCompletion> searchCompletions(String keyword) {
    return keyword == null || keyword.isBlank()
        ? List.of()
        : repository.searchCompletions(keyword.strip(), COMPLETION_RESULTS);
  }

  /** A5: báo cáo APP-43 chỉ có chữ và ảnh nên admin tự tìm và gắn lượt bị báo cáo. */
  @Transactional
  public ModerationItemDetail linkCompletion(long id, Long completionId, Actor actor) {
    lockPending(id, actor);
    if (completionId != null && repository.completion(completionId).isEmpty()) {
      throw new NotFoundException("Lượt hoàn thành không còn.");
    }
    repository.linkCompletion(id, completionId, actor.id(), Instant.now(clock));
    return detail(id, actor.adminId());
  }

  /** A6: hạn thành 7 ngày làm việc tính từ lúc gửi (BR-04, NFR-06). */
  @Transactional
  public ModerationItemDetail moveToPhotoRemoval(long id, Actor actor) {
    Item item = lockPending(id, actor);
    // Sự cố an toàn giữ hạn 24 giờ
    if (!"USER_REPORT".equals(item.queue()) || "SAFETY".equals(item.category())) {
      throw new ApiException(ErrorCode.CONFLICT, "Không chuyển được mục này.");
    }
    repository.moveToPhotoRemoval(
        id, ReportDeadline.ofPhotoRemoval(item.sentAt()), actor.id(), Instant.now(clock));
    audit.log(
        actor.id(),
        actor.role(),
        actor.ipAddress(),
        "REPORT_MOVE_PHOTO_REMOVAL",
        "REPORT",
        String.valueOf(id),
        null);
    return detail(id, actor.adminId());
  }

  /** AC-01, A1, A2, A3, A4. */
  @Transactional
  public ModerationItemDetail decide(long id, ModerationDecisionRequest request, Actor actor) {
    Item item = lockPending(id, actor);
    String note = blankToNull(request.note());
    String reply = blankToNull(request.reply());
    // NFR-06: yêu cầu gỡ ảnh phải báo kết quả cho người yêu cầu
    if (reply == null && PHOTO_REMOVAL.equals(item.queue()) && item.canReply()) {
      throw new BusinessException(MsgCode.MSG_A15_04);
    }
    Action action = request.action();
    boolean onCompletion = action != Action.DISMISS;
    if (onCompletion && item.completionId() == null) {
      throw new ApiException(ErrorCode.CONFLICT, "Bạn chọn lượt hoàn thành bị báo cáo trước.");
    }
    switch (action) {
      case HIDE_PHOTO -> completions.hidePhoto(item.completionId());
      case CANCEL_COMPLETION -> completions.cancel(item.completionId(), actor.id(), note);
      // Tự ghi hành động và nhật ký với đối tượng là người dùng
      case LOCK_ACCOUNT ->
          locks.lock(
              repository.completion(item.completionId()).orElseThrow().submittedById(),
              note,
              id,
              actor);
      case DISMISS -> {}
    }

    Instant now = Instant.now(clock);
    repository.saveNote(id, note, actor.id(), now);
    repository.assign(id, actor.adminId());
    if (action != Action.LOCK_ACCOUNT) {
      recordAction(id, item, action, note, actor, now);
    }
    if (reply == null) {
      repository.close(id, actor.id(), now);
    } else {
      // V-01, A4
      replies.reply(id, reply, actor.id());
    }
    // Mục 13
    ServerEvents.record("moderation_action", "queue", item.queue(), "action", action);
    return detail(id, actor.adminId());
  }

  private void recordAction(
      long id, Item item, Action action, String note, Actor actor, Instant now) {
    boolean onCompletion = action != Action.DISMISS;
    long target = onCompletion ? item.completionId() : id;
    repository.addAction(
        id,
        action.name(),
        onCompletion ? "COMPLETION" : "REPORT",
        target,
        actor.adminId(),
        note,
        now);
    // BR-03
    audit.log(
        actor.id(),
        actor.role(),
        actor.ipAddress(),
        "REPORT_" + action,
        onCompletion ? "MISSION_COMPLETION" : "REPORT",
        String.valueOf(target),
        "Báo cáo #" + id + (note == null ? "" : " – " + note));
  }

  /** Ảnh riêng tư (NFR-06): chỉ phát qua API có quyền ADM-15. */
  @Transactional(readOnly = true)
  public Photo attachment(long id, long attachmentId) {
    return photo(storage, repository.attachmentKey(id, attachmentId));
  }

  /** Ảnh kép của lượt đang gắn; admin vẫn xem được ảnh đã ẩn để đối chiếu. */
  @Transactional(readOnly = true)
  public Photo completionPhoto(long id) {
    return photo(storage, repository.completionPhotoKey(id));
  }

  /** Đọc ảnh riêng tư để trả qua API; không có khóa thì báo 404. */
  static Photo photo(FileStorage storage, Optional<String> found) {
    String key = found.orElseThrow(() -> new NotFoundException("Ảnh không còn."));
    try (InputStream in = storage.read(key)) {
      String type =
          key.endsWith(".png") ? "image/png" : key.endsWith(".heic") ? "image/heic" : "image/jpeg";
      return new Photo(in.readAllBytes(), type);
    } catch (IOException e) {
      throw new UncheckedIOException(e);
    }
  }

  /** Mục còn chờ xử lý và không bị người khác giữ. */
  private Item lockPending(long id, Actor actor) {
    Item item =
        repository
            .lock(id, actor.adminId(), Instant.now(clock).minus(HOLD_TIMEOUT))
            .orElseThrow(() -> new NotFoundException("Báo cáo không còn."));
    if (!item.pending()) {
      throw new ApiException(ErrorCode.CONFLICT, "Mục này đã được xử lý.");
    }
    // E1
    if (item.holderId() != null) {
      throw new BusinessException(MsgCode.MSG_A15_02, HttpStatus.CONFLICT)
          .param("Tên", repository.adminName(item.holderId()));
    }
    return item;
  }

  private ModerationItemDetail detail(long id, long adminId) {
    Instant now = Instant.now(clock);
    Item i =
        repository
            .find(id, adminId, now.minus(HOLD_TIMEOUT))
            .orElseThrow(() -> new NotFoundException("Báo cáo không còn."));
    boolean pending = i.pending();
    return new ModerationItemDetail(
        i.id(),
        i.queue(),
        i.category(),
        i.description(),
        i.reporterName(),
        i.reporterUserId() == null ? null : "GT-%06d".formatted(i.reporterUserId()),
        i.reporterEmail(),
        i.canReply(),
        i.sentAt(),
        i.dueAt(),
        pending && i.dueAt() != null && i.dueAt().isBefore(now),
        i.status(),
        i.appVersion(),
        i.osVersion(),
        i.deviceModel(),
        repository.attachmentIds(id),
        i.completionId() == null ? null : repository.completion(i.completionId()).orElse(null),
        i.completionId() == null
            ? List.of()
            : repository.history(i.completionId(), id, HISTORY_SIZE),
        pending && i.holderId() != null ? repository.adminName(i.holderId()) : null,
        i.internalNote(),
        i.responseText(),
        pending ? null : repository.actionOf(id).orElse(null),
        pending || i.assignedAdminId() == null ? null : repository.adminName(i.assignedAdminId()));
  }

  private static String blankToNull(String text) {
    return text == null || text.isBlank() ? null : text.strip();
  }
}
