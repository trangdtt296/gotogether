package vn.gotogether.auth.service.account;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import lombok.RequiredArgsConstructor;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Component;
import vn.gotogether.auth.api.SessionRevokeReason;
import vn.gotogether.auth.domain.SecurityEventType;
import vn.gotogether.auth.service.AppSessionService;
import vn.gotogether.auth.service.account.AccountDeletionNotifier.DeletionRequested;
import vn.gotogether.auth.service.login.LoginContext;
import vn.gotogether.auth.service.login.SecurityEventLogger;
import vn.gotogether.users.api.UserAccountApi;
import vn.gotogether.users.api.UserAccountApi.DeletionSource;
import vn.gotogether.users.api.UserAccountApi.LoginAccount;

/**
 * Bắt đầu 30 ngày chờ xóa sau khi đã xác thực, giống nhau ở app (APP-42 A3, BR-11) và trang công
 * khai (ADM-24 BR-03). Gọi trong giao dịch của nơi dùng.
 */
@Component
@RequiredArgsConstructor
class PendingDeletionStarter {

  /** APP-42 BR-11: thời gian chờ xóa, cố định 30 ngày trong SRS (MSG-42-04, MSG-42-05). */
  private static final Duration PENDING_PERIOD = Duration.ofDays(30);

  private final UserAccountApi users;
  private final AppSessionService appSessions;
  private final SecurityEventLogger securityEvents;
  private final ApplicationEventPublisher publisher;
  private final Clock clock;

  /** Trả về thời điểm xóa vĩnh viễn. */
  Instant start(LoginAccount account, DeletionSource source, LoginContext ctx) {
    Instant now = Instant.now(clock);
    Instant purgeAfter = now.plus(PENDING_PERIOD);
    users.requestDeletion(account.id(), source, now, purgeAfter);
    // APP-42 A3 bước 3: đăng xuất trên mọi thiết bị
    appSessions.revokeAll(account.id(), null, SessionRevokeReason.ACCOUNT_DELETED);
    securityEvents.log(SecurityEventType.ACCOUNT_DELETION_REQUESTED, account.id(), null, ctx, null);
    if (account.email() != null) {
      publisher.publishEvent(new DeletionRequested(account.email(), purgeAfter));
    }
    return purgeAfter;
  }
}
