package vn.gotogether.auth.dto.response;

import java.time.Instant;

/** Đã nhận yêu cầu bản sao dữ liệu (ADM-24 A2, MSG-A24-07). */
public record WebDataExportResult(Instant dueAt) {}
