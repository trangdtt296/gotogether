package vn.gotogether.moderation.dto.response;

import java.time.Instant;

/** Một kết quả tìm nhóm (ADM-17 luồng chính 1). */
public record AdminGroupRow(
    long id,
    String name,
    String inviteCode,
    String cityName,
    String leaderName,
    int memberCount,
    Instant createdAt,
    String status) {}
