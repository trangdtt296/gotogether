package vn.gotogether.stamps.dto.response;

import java.time.Instant;

/**
 * Một hình tem ở ADM-20.
 *
 * @param builtIn hình có sẵn: web và app vẽ theo {@code key}, không có ảnh
 * @param missionCount số nhiệm vụ đang dùng hình này
 * @param badgeCount số huy hiệu đang dùng hình này
 */
public record AdminStampIcon(
    long id,
    String key,
    String name,
    boolean builtIn,
    String imageUrl,
    boolean enabled,
    int missionCount,
    int badgeCount,
    Instant createdAt) {}
