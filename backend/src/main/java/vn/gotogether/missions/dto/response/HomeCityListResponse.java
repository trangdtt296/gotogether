package vn.gotogether.missions.dto.response;

import io.swagger.v3.oas.annotations.media.Schema;
import java.util.List;

/**
 * Bảng "Chọn thành phố" (APP-08).
 *
 * @param nearbyCityId thành phố chứa vị trí hiện tại; rỗng khi không gửi vị trí hoặc đang ở ngoài
 *     các thành phố (V-02)
 */
public record HomeCityListResponse(
    @Schema(requiredMode = Schema.RequiredMode.REQUIRED) List<HomeCityOption> cities,
    Long nearbyCityId) {

  /**
   * @param missionCount số nhiệm vụ tuần này (BR-04); rỗng khi thành phố chưa mở mùa (QĐ-77)
   */
  public record HomeCityOption(
      @Schema(requiredMode = Schema.RequiredMode.REQUIRED) long id,
      @Schema(requiredMode = Schema.RequiredMode.REQUIRED) String name,
      Integer missionCount) {}
}
