package vn.gotogether.missions.dto.response;

import java.time.Instant;

/**
 * Nhiệm vụ để mở ở ADM-04.
 *
 * @param status DRAFT, READY, SCHEDULED, PUBLISHED, ARCHIVED (như ADM-03)
 * @param rulesLocked BR-03: đã lên lịch / phát hành, chỉ sửa được tên, mô tả, ảnh
 * @param readOnly nhiệm vụ đã lưu trữ, không sửa được
 * @param imageUrl địa chỉ CDN của ảnh; null khi chưa cấu hình CDN (lấy qua API ảnh)
 * @param proposerName chỉ có khi người đề xuất bật "Hiện tên tôi"
 */
public record MissionDetailResponse(
    long id,
    String code,
    String title,
    String description,
    long cityId,
    String cityName,
    String type,
    Double latitude,
    Double longitude,
    Integer radiusM,
    String address,
    String difficulty,
    boolean hasUnverifiableRule,
    String imageKey,
    String imageUrl,
    String source,
    String proposerName,
    String status,
    long releaseCount,
    boolean rulesLocked,
    boolean readOnly,
    Instant updatedAt) {}
