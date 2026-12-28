package vn.gotogether.moderation.dto.response;

import java.time.Instant;

/**
 * Một lượt hoàn thành của nhóm (ADM-17 luồng chính 2).
 *
 * @param faceCount số khuôn mặt app đã đếm (QĐ-68)
 * @param photoHidden ảnh kép đã bị ẩn ở ADM-15 thì không xem được ở ADM-17 (BR-06)
 */
public record GroupCompletionRow(
    long completionId,
    String missionCode,
    String missionTitle,
    String seasonName,
    String difficulty,
    int points,
    int stampCount,
    Instant completedAt,
    String status,
    int faceCount,
    boolean photoHidden) {}
