package vn.gotogether.missions.dto.response;

import io.swagger.v3.oas.annotations.media.Schema;
import java.time.Instant;
import vn.gotogether.missions.api.StampIcon;

/**
 * Chi tiết nhiệm vụ và trạng thái của nhóm ở thành phố nhiệm vụ (APP-09).
 *
 * @param singlePoint nhiệm vụ một điểm (BR-01); {@code false} là tự do trong thành phố
 * @param area vùng thành phố để vẽ bản đồ của nhiệm vụ tự do
 * @param deadline 23:59:59 ngày cuối của tuần nhiệm vụ (V-02, BR-08)
 * @param proposerName người đề xuất; rỗng khi không phải đề xuất hoặc chọn ẩn tên (BR-04)
 * @param group nhóm của người dùng ở thành phố của nhiệm vụ (BR-06)
 * @param otherGroupName nhóm ở thành phố khác, khi trạng thái là OTHER_CITY (BR-10)
 * @param stampIcon hình ở giữa con tem (ADM-04 BR-09); rỗng thì dùng hình theo độ khó
 */
public record AppMissionResponse(
    @Schema(requiredMode = Schema.RequiredMode.REQUIRED) long id,
    @Schema(requiredMode = Schema.RequiredMode.REQUIRED) long cityId,
    @Schema(requiredMode = Schema.RequiredMode.REQUIRED) String cityName,
    @Schema(requiredMode = Schema.RequiredMode.REQUIRED) String title,
    @Schema(requiredMode = Schema.RequiredMode.REQUIRED) String description,
    @Schema(
            requiredMode = Schema.RequiredMode.REQUIRED,
            allowableValues = {"EASY", "MEDIUM", "HARD"})
        String difficulty,
    @Schema(requiredMode = Schema.RequiredMode.REQUIRED) int points,
    @Schema(requiredMode = Schema.RequiredMode.REQUIRED) boolean singlePoint,
    String address,
    Double latitude,
    Double longitude,
    Integer radiusM,
    AppMissionArea area,
    @Schema(requiredMode = Schema.RequiredMode.REQUIRED) Instant deadline,
    String proposerName,
    @Schema(requiredMode = Schema.RequiredMode.REQUIRED) AppMissionStatus groupStatus,
    AppMissionGroup group,
    String otherGroupName,
    String otherGroupCityName,
    Instant completedAt,
    StampIcon stampIcon) {

  /** Thứ tự ưu tiên khi nhiều điều kiện cùng đúng: đã làm, hết hạn, nhóm (BR-05). */
  public enum AppMissionStatus {
    COMPLETED,
    EXPIRED,
    PENDING_APPROVAL,
    OTHER_CITY,
    NO_GROUP,
    NEED_MEMBERS,
    READY
  }

  public record AppMissionGroup(
      @Schema(requiredMode = Schema.RequiredMode.REQUIRED) long id,
      @Schema(requiredMode = Schema.RequiredMode.REQUIRED) String name) {}

  public record AppMissionArea(
      @Schema(requiredMode = Schema.RequiredMode.REQUIRED) double minLat,
      @Schema(requiredMode = Schema.RequiredMode.REQUIRED) double minLng,
      @Schema(requiredMode = Schema.RequiredMode.REQUIRED) double maxLat,
      @Schema(requiredMode = Schema.RequiredMode.REQUIRED) double maxLng) {}
}
