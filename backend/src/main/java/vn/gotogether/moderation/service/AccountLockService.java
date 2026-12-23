package vn.gotogether.moderation.service;

import java.time.Clock;
import java.time.Instant;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.auth.api.AuthSessionApi;
import vn.gotogether.auth.api.SessionRevokeReason;
import vn.gotogether.moderation.repository.ModerationItemRepository;
import vn.gotogether.moderation.service.ModerationReviewService.Actor;
import vn.gotogether.shared.audit.AdminAuditLogger;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.users.api.UserAdminApi;

/** Khóa, mở khóa tài khoản người chơi: từ ADM-16 hoặc từ một báo cáo ở ADM-15 (A3). */
@Service
@RequiredArgsConstructor
public class AccountLockService {

  private static final int REASON_MIN = 10;
  private static final int REASON_MAX = 300;

  private final UserAdminApi users;
  private final AuthSessionApi sessions;
  private final ModerationItemRepository actions;
  private final AdminAuditLogger audit;
  private final Clock clock;

  /**
   * AC-01, BR-01: khóa, đăng xuất mọi thiết bị, chuyển quyền trưởng nhóm.
   *
   * @param reportId báo cáo dẫn tới việc khóa, {@code null} khi khóa thẳng ở ADM-16
   */
  @Transactional
  public void lock(long userId, String reason, Long reportId, Actor actor) {
    String text = checkReason(reason);
    users.lock(userId);
    sessions.revokeAllAppSessions(userId, SessionRevokeReason.ACCOUNT_LOCKED);
    record("LOCK_ACCOUNT", "USER_LOCK", userId, text, reportId, actor);
  }

  /** AC-02, A1. */
  @Transactional
  public void unlock(long userId, String reason, Actor actor) {
    String text = checkReason(reason);
    users.unlock(userId);
    record("UNLOCK_ACCOUNT", "USER_UNLOCK", userId, text, null, actor);
  }

  /** BR-02: nhật ký quản trị; bảng xử lý vi phạm để hiện ở tab Vi phạm. */
  private void record(
      String action, String auditAction, long userId, String reason, Long reportId, Actor actor) {
    actions.addAction(
        reportId, action, "USER", userId, actor.adminId(), reason, Instant.now(clock));
    audit.log(
        actor.id(),
        actor.role(),
        actor.ipAddress(),
        auditAction,
        "APP_USER",
        String.valueOf(userId),
        reportId == null ? reason : "Báo cáo #" + reportId + " – " + reason);
  }

  /** V-01. */
  private static String checkReason(String reason) {
    String text = reason == null ? "" : reason.strip();
    int length = text.codePointCount(0, text.length());
    if (length < REASON_MIN || length > REASON_MAX) {
      throw new BusinessException(MsgCode.MSG_A16_05);
    }
    return text;
  }
}
