package vn.gotogether.users.dto.response;

import java.time.Instant;
import java.util.List;
import vn.gotogether.settings.api.LegalDocumentType;

/**
 * Màn ADM-26 của một văn bản.
 *
 * @param drafts bản nháp phiên bản mới, sửa gần nhất trước
 * @param nextVersionReconsent số phiên bản nếu đăng có bắt đồng ý lại (tăng số chính)
 * @param nextVersionMinor số phiên bản nếu đăng không bắt đồng ý lại (tăng số phụ, A1)
 * @param earliestEffectiveAt phiên bản mới phải hiệu lực sau thời điểm này (hiệu lực của phiên bản
 *     mới nhất); null khi chưa có phiên bản
 * @param reconsentUserCount số tài khoản đang hoạt động, sẽ được hỏi đồng ý lại (MSG-A26-01 {n})
 */
public record LegalDocumentAdminResponse(
    LegalDocumentType type,
    List<LegalDocumentDraftAdminResponse> drafts,
    List<LegalDocumentVersionAdminResponse> versions,
    String nextVersionReconsent,
    String nextVersionMinor,
    Instant earliestEffectiveAt,
    long reconsentUserCount) {}
