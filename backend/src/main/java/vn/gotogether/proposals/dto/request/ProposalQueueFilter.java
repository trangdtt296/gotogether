package vn.gotogether.proposals.dto.request;

import java.time.Instant;

/**
 * Bộ lọc hàng chờ đề xuất (ADM-06 A1); {@code null} là không lọc.
 *
 * @param from gửi (hoặc gửi lại) từ thời điểm này
 * @param before gửi trước thời điểm này
 */
public record ProposalQueueFilter(
    String keyword, Long cityId, String status, Instant from, Instant before) {}
