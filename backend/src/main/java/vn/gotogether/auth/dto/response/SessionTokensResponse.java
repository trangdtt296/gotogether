package vn.gotogether.auth.dto.response;

import java.time.Instant;

/**
 * Cặp token trả cho app. Refresh token dùng 1 lần: mỗi lần làm mới nhận token mới, token cũ hết
 * hiệu lực.
 */
public record SessionTokensResponse(
    String accessToken,
    Instant accessTokenExpiresAt,
    String refreshToken,
    Instant refreshTokenExpiresAt) {}
