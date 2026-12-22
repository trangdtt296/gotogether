package vn.gotogether.auth.dto.response;

import java.time.Instant;
import vn.gotogether.settings.api.LegalDocumentType;

/** Một văn bản cần tích đồng ý ở bảng MSG-03-13 (BR-10). */
public record ConsentDocumentResponse(
    long id, LegalDocumentType type, int versionNo, Instant effectiveAt) {}
