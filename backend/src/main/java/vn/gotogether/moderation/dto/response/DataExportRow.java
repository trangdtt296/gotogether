package vn.gotogether.moderation.dto.response;

import java.time.Instant;

/**
 * Một yêu cầu bản sao dữ liệu (ADM-16 luồng chính 4).
 *
 * @param status {@code PENDING} chờ gửi, {@code SENT} đã gửi link, {@code EXPIRED} link đã hết hạn
 */
public record DataExportRow(
    long id,
    long userId,
    String userCode,
    String username,
    String displayName,
    String email,
    Instant requestedAt,
    Instant dueAt,
    boolean overdue,
    String status,
    Instant sentAt,
    Instant expiresAt,
    String senderName) {}
