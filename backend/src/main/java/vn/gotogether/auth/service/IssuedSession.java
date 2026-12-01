package vn.gotogether.auth.service;

import java.time.Instant;

/** Kết quả tạo / làm mới phiên: refresh token gốc chỉ trả về một lần, database giữ bản băm. */
public record IssuedSession(
    long sessionId,
    String accessToken,
    Instant accessTokenExpiresAt,
    String refreshToken,
    Instant refreshTokenExpiresAt) {}
