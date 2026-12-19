package vn.gotogether.proposals.dto.response;

import java.time.Instant;

/**
 * Nội dung đề xuất ở ADM-07.
 *
 * @param approvedCount số đề xuất đã được duyệt của người gửi
 * @param viewerName người khác đang xử lý (ADM-06 BR-03); có thì chỉ xem
 * @param missionId nhiệm vụ Nháp đã tạo khi duyệt
 */
public record ProposalReviewResponse(
    long id,
    String title,
    String description,
    String status,
    Instant sentAt,
    long cityId,
    String cityName,
    boolean free,
    String address,
    Double latitude,
    Double longitude,
    String difficulty,
    boolean showName,
    String senderName,
    int approvedCount,
    int resubmitCount,
    String reviewerNote,
    String viewerName,
    Long missionId) {}
