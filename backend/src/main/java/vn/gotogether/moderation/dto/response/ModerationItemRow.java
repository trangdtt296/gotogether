package vn.gotogether.moderation.dto.response;

import java.time.Instant;

/**
 * Một dòng hàng chờ (ADM-15).
 *
 * @param category {@code null} với yêu cầu gửi từ trang công khai
 * @param reporterName {@code null} khi người gửi đã xóa tài khoản
 * @param overdue còn chờ xử lý và đã quá hạn (BR-04)
 * @param handlerName người khác đang mở mục này (E1)
 */
public record ModerationItemRow(
    long id,
    String category,
    String reporterName,
    Instant sentAt,
    Instant dueAt,
    boolean overdue,
    String status,
    String handlerName) {}
