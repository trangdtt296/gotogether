package vn.gotogether.missions.dto.response;

import java.time.Instant;
import vn.gotogether.missions.api.StampIconApi.StampIconOption;

/**
 * Nhiệm vụ để mở ở ADM-04.
 *
 * @param status DRAFT, READY, SCHEDULED, PUBLISHED (như ADM-03)
 * @param rulesLocked BR-03: đã lên lịch / phát hành, chỉ sửa được tên, mô tả
 * @param stampIcon hình tem đang chọn, kể cả hình đã tắt (BR-09); rỗng thì theo độ khó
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
    StampIconOption stampIcon,
    String source,
    String proposerName,
    String status,
    long releaseCount,
    boolean rulesLocked,
    Instant updatedAt) {}
