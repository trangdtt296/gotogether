package vn.gotogether.auth.service.login;

import java.time.Instant;
import java.util.List;
import vn.gotogether.auth.domain.LoginResult;
import vn.gotogether.auth.service.IssuedSession;
import vn.gotogether.settings.api.LegalDocumentApi.LegalDocumentRef;

/**
 * Kết quả đăng nhập không phải lỗi. Lỗi (MSG-03-03, 04, 05, 07, 10, 11, MSG-01-05) ném {@code
 * BusinessException}.
 */
public record LoginOutcome(
    LoginResult result,
    IssuedSession session,
    boolean profileCompleted,
    boolean newAccount,
    boolean restored,
    Instant purgeAfter,
    List<LegalDocumentRef> consentDocuments) {

  static LoginOutcome success(
      IssuedSession session, boolean profileCompleted, boolean newAccount, boolean restored) {
    return new LoginOutcome(
        LoginResult.SUCCESS, session, profileCompleted, newAccount, restored, null, List.of());
  }

  static LoginOutcome pendingDeletion(Instant purgeAfter) {
    return new LoginOutcome(
        LoginResult.PENDING_DELETION, null, false, false, false, purgeAfter, List.of());
  }

  static LoginOutcome consentRequired(List<LegalDocumentRef> documents) {
    return new LoginOutcome(
        LoginResult.CONSENT_REQUIRED, null, false, true, false, null, documents);
  }
}
