package vn.gotogether.users.dto.response;

import java.time.Instant;
import vn.gotogether.settings.api.LegalDocumentType;

/**
 * Một bản nháp phiên bản mới trên ADM-26 (chưa có số phiên bản).
 *
 * @param content HTML đã lọc
 * @param effectiveAt thời điểm hiệu lực dự kiến, null khi chưa đặt
 * @param updatedAt lần lưu gần nhất
 */
public record LegalDocumentDraftAdminResponse(
    long id,
    LegalDocumentType type,
    String content,
    String changeSummary,
    Instant effectiveAt,
    boolean requireReconsent,
    Instant updatedAt) {}
