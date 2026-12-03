package vn.gotogether.settings.dto.response;

import java.time.Instant;
import vn.gotogether.settings.api.LegalDocumentType;

/**
 * Văn bản Điều khoản / Chính sách đang hiệu lực (ADM-26), app hiển thị trong app (A5 của APP-49).
 *
 * @param content văn bản thường, xuống dòng bằng {@code \n}
 */
public record LegalDocumentResponse(
    long id, LegalDocumentType type, int versionNo, Instant effectiveAt, String content) {}
