package vn.gotogether.auth.dto.response;

import io.swagger.v3.oas.annotations.media.Schema;
import java.time.Instant;
import java.util.List;
import vn.gotogether.users.api.AccountStatus;

/**
 * Trạng thái phiên khi mở app (APP-07 BR-14, V-04 → V-07).
 *
 * @param consentUpdate chỉ có khi {@code consentRequired}
 */
public record SessionStatusResponse(
    AccountStatus accountStatus,
    boolean profileCompleted,
    boolean consentRequired,
    @Schema(nullable = true) ConsentUpdate consentUpdate) {

  /** Nội dung bảng đồng ý điều khoản mới (A8, MSG-03-13). */
  public record ConsentUpdate(
      List<ConsentDocumentResponse> documents, Instant updatedAt, String changeSummary) {}
}
