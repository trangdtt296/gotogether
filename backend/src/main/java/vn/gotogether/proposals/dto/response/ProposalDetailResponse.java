package vn.gotogether.proposals.dto.response;

import java.time.Instant;

/**
 * APP-44 Chi tiết đề xuất, nội dung đúng như lúc gửi (BR-01).
 *
 * @param reviewerNote chỉ có khi Cần bổ sung hoặc Từ chối (BR-02)
 * @param weekNo tuần dự kiến phát hành khi đã lên lịch
 * @param missionId chỉ có khi nhiệm vụ đã mở (nút "Xem nhiệm vụ")
 */
public record ProposalDetailResponse(
    long id,
    String title,
    String description,
    String status,
    Instant submittedAt,
    String cityName,
    boolean free,
    String address,
    Double latitude,
    Double longitude,
    boolean showName,
    String reviewerNote,
    Integer weekNo,
    Long missionId) {}
