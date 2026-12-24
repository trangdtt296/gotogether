package vn.gotogether.auth.dto.response;

import java.time.Instant;

/** Đã nhận yêu cầu xóa (ADM-24, MSG-A24-02). */
public record WebDeletionResult(Instant purgeAfter) {}
