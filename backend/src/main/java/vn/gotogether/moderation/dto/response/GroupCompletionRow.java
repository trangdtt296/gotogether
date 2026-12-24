package vn.gotogether.moderation.dto.response;

import java.time.Instant;

/** Một lượt hoàn thành của nhóm (ADM-17 luồng chính 2). */
public record GroupCompletionRow(
    long completionId,
    String missionCode,
    String missionTitle,
    String seasonName,
    String difficulty,
    int points,
    int stampCount,
    Instant completedAt,
    String status) {}
