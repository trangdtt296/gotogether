package vn.gotogether.moderation.dto.response;

import java.time.Instant;

/** Một kết quả tìm người dùng (ADM-16 luồng chính 1). */
public record AdminUserRow(
    long id,
    String code,
    String username,
    String displayName,
    String email,
    String mainCityName,
    Instant joinedAt,
    String status) {}
