package vn.gotogether.settings.dto.response;

import java.time.Instant;
import vn.gotogether.settings.api.LegalDocumentType;

/**
 * Văn bản Điều khoản / Chính sách đang hiệu lực (ADM-26), app hiển thị trong app (A5 của APP-49).
 *
 * @param versionNo số chính của phiên bản
 * @param versionLabel số phiên bản hiển thị, vd {@code 3.1} (ADM-26 A1)
 * @param content văn bản thường, xuống dòng bằng {@code \n}
 */
public record LegalDocumentResponse(
    long id,
    LegalDocumentType type,
    int versionNo,
    String versionLabel,
    Instant effectiveAt,
    String content) {}
