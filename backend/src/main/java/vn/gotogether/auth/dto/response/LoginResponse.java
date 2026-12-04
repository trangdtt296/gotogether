package vn.gotogether.auth.dto.response;

import java.time.Instant;
import java.util.List;
import vn.gotogether.auth.domain.LoginResult;

/**
 * Kết quả đăng nhập (APP-03).
 *
 * @param result {@code SUCCESS} (có {@code tokens}), {@code PENDING_DELETION} (A8: hiện MSG-03-12
 *     với {@code purgeAfter}), {@code CONSENT_REQUIRED} (A10: hiện bảng đồng ý với {@code
 *     consentDocuments})
 * @param profileCompleted hồ sơ đã hoàn tất; chưa thì app mở APP-05 (BR-08)
 * @param newAccount tài khoản vừa tạo qua Google / Apple
 * @param restored vừa khôi phục tài khoản chờ xóa: app hiện MSG-03-14
 * @param purgeAfter ngày xóa vĩnh viễn (MSG-03-12)
 */
public record LoginResponse(
    LoginResult result,
    SessionTokensResponse tokens,
    boolean profileCompleted,
    boolean newAccount,
    boolean restored,
    Instant purgeAfter,
    List<ConsentDocumentResponse> consentDocuments) {}
