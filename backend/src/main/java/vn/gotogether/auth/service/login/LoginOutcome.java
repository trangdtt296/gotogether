package vn.gotogether.auth.service.login;

import java.time.Instant;
import java.util.List;
import vn.gotogether.auth.service.IssuedSession;
import vn.gotogether.settings.api.LegalDocumentApi.LegalDocumentRef;

/**
 * Kết quả đăng nhập không phải lỗi. Lỗi (MSG-03-03, 04, 05, 07, 10, 11, MSG-01-05) ném {@code
 * BusinessException}.
 */
public record LoginOutcome(
    Result result,
    IssuedSession session,
    boolean profileCompleted,
    boolean newAccount,
    boolean restored,
    Instant purgeAfter,
    List<LegalDocumentRef> consentDocuments) {

  public enum Result {
    /** Đăng nhập xong, có phiên. */
    SUCCESS,
    /** A8: tài khoản đang chờ xóa, hỏi khôi phục (MSG-03-12). Chưa có phiên. */
    PENDING_DELETION,
    /** A10: tạo tài khoản mới qua Google / Apple, cần đồng ý điều khoản (MSG-03-13). */
    CONSENT_REQUIRED
  }

  static LoginOutcome success(
      IssuedSession session, boolean profileCompleted, boolean newAccount, boolean restored) {
    return new LoginOutcome(
        Result.SUCCESS, session, profileCompleted, newAccount, restored, null, List.of());
  }

  static LoginOutcome pendingDeletion(Instant purgeAfter) {
    return new LoginOutcome(
        Result.PENDING_DELETION, null, false, false, false, purgeAfter, List.of());
  }

  static LoginOutcome consentRequired(List<LegalDocumentRef> documents) {
    return new LoginOutcome(Result.CONSENT_REQUIRED, null, false, true, false, null, documents);
  }
}
