package vn.gotogether.stamps.dto.response;

import java.time.Instant;

/**
 * Một mẫu poster ở ADM-20.
 *
 * @param builtIn mẫu "Cơ bản" có sẵn: không có ảnh nền, app vẽ theo bộ giao diện
 */
public record AdminPosterTemplate(
    long id,
    String name,
    boolean builtIn,
    String textTone,
    String backgroundPortraitUrl,
    String backgroundSquareUrl,
    boolean enabled,
    Instant createdAt) {}
