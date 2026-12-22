package vn.gotogether.proposals.dto.response;

import java.time.Instant;

/**
 * Một dòng của hàng chờ đề xuất (ADM-06).
 *
 * @param sentAt lần gửi hoặc gửi lại gần nhất
 * @param viewerName người khác đang mở đề xuất ở ADM-07 (BR-03); {@code null} là không có
 */
public record AdminProposalResponse(
    long id,
    String title,
    String cityName,
    String senderName,
    Instant sentAt,
    String status,
    int resubmitCount,
    String viewerName) {}
