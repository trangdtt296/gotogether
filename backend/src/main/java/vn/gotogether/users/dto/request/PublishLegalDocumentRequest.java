package vn.gotogether.users.dto.request;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.time.Instant;

/**
 * Đăng phiên bản mới (ADM-26 AC-01). Máy chủ kiểm tra V-01, V-02 và trả MSG-A26-02 / 03 / 04.
 *
 * @param content văn bản thường, xuống dòng bằng {@code \n}; giới hạn độ dài để chặn gửi quá lớn
 * @param changeSummary tóm tắt thay đổi, ≤ 300 ký tự (10–300 khi bắt đồng ý lại)
 */
public record PublishLegalDocumentRequest(
    @Size(max = 200_000) String content,
    @Size(max = 1000) String changeSummary,
    Instant effectiveAt,
    @NotNull Boolean requireReconsent) {}
