package vn.gotogether.settings.dto.response;

import java.time.Instant;
import vn.gotogether.settings.api.LegalContentFormat;
import vn.gotogether.settings.api.LegalDocumentType;

/**
 * Văn bản Điều khoản / Chính sách đang hiệu lực (ADM-26), hiện ở trang công khai mà app mở.
 *
 * @param versionNo số chính của phiên bản
 * @param versionLabel số phiên bản hiển thị, vd {@code 3.1} (ADM-26 A1)
 * @param content nội dung theo {@code contentFormat}: HTML đã lọc ở máy chủ, hoặc văn bản thường
 *     xuống dòng bằng {@code \n} (phiên bản cũ)
 */
public record LegalDocumentResponse(
    long id,
    LegalDocumentType type,
    int versionNo,
    String versionLabel,
    Instant effectiveAt,
    String content,
    LegalContentFormat contentFormat) {}
