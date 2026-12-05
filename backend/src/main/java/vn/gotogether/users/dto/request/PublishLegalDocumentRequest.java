package vn.gotogether.users.dto.request;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.time.Instant;

/**
 * Đăng phiên bản mới (ADM-26 AC-01). Máy chủ kiểm tra V-01, V-02 và trả MSG-A26-02 / 03 / 04.
 *
 * @param content HTML từ trình soạn thảo (máy chủ lọc lại); giới hạn độ dài để chặn gửi quá lớn
 * @param changeSummary tóm tắt thay đổi, ≤ 300 ký tự (10–300 khi bắt đồng ý lại)
 * @param draftId bản nháp được đăng (xóa sau khi đăng); null khi đăng thẳng
 */
public record PublishLegalDocumentRequest(
    @Size(max = 500_000) String content,
    @Size(max = 1000) String changeSummary,
    Instant effectiveAt,
    @NotNull Boolean requireReconsent,
    Long draftId) {}
