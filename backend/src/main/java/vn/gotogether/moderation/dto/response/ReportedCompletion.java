package vn.gotogether.moderation.dto.response;

import java.time.Instant;

/**
 * Lượt hoàn thành gắn với báo cáo (ADM-15).
 *
 * @param faceCount số khuôn mặt app đã đếm (BR-05, QĐ-68)
 * @param stampCount số người còn giữ tem của lượt, dùng cho MSG-A15-01
 * @param seasonFinalized mùa đã chốt thì không hủy được (BR-06)
 */
public record ReportedCompletion(
    long id,
    String missionCode,
    String missionTitle,
    String difficulty,
    int points,
    String groupName,
    String cityName,
    String seasonName,
    boolean seasonFinalized,
    int memberCount,
    int stampCount,
    long submittedById,
    String submittedByName,
    String submittedByUsername,
    String submittedByStatus,
    Instant completedAt,
    int faceCount,
    boolean photoHidden,
    String status) {}
