package vn.gotogether.users.dto.request;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.time.Instant;

/**
 * Lưu bản nháp phiên bản mới (ADM-26). Chưa kiểm tra V-01, V-02; tóm tắt quá 300 ký tự thì trả
 * MSG-A26-02.
 *
 * @param content HTML từ trình soạn thảo (máy chủ lọc lại)
 * @param effectiveAt thời điểm hiệu lực dự kiến, có thể để trống
 */
public record SaveLegalDocumentDraftRequest(
    @Size(max = 500_000) String content,
    @Size(max = 1000) String changeSummary,
    Instant effectiveAt,
    @NotNull Boolean requireReconsent) {}
