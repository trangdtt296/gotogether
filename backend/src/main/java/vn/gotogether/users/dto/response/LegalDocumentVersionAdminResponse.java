package vn.gotogether.users.dto.response;

import java.time.Instant;
import vn.gotogether.settings.api.LegalDocumentAdminApi.VersionStatus;
import vn.gotogether.settings.api.LegalDocumentType;

/**
 * Một phiên bản văn bản trên ADM-26.
 *
 * @param versionLabel số phiên bản hiển thị, vd {@code 2.1}
 * @param consentCount số lượt người dùng đã đồng ý phiên bản này
 */
public record LegalDocumentVersionAdminResponse(
    long id,
    LegalDocumentType type,
    String versionLabel,
    Instant effectiveAt,
    boolean requireReconsent,
    String changeSummary,
    String content,
    VersionStatus status,
    long consentCount,
    Instant publishedAt) {}
