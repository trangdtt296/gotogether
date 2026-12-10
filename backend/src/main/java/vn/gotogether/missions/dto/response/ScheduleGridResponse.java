package vn.gotogether.missions.dto.response;

import io.swagger.v3.oas.annotations.media.Schema;
import java.time.Instant;
import java.util.List;

/** Lưới tuần của một mùa cho một thành phố (ADM-05 luồng chính bước 1). */
public record ScheduleGridResponse(
    @Schema(requiredMode = Schema.RequiredMode.REQUIRED) long seasonId,
    @Schema(requiredMode = Schema.RequiredMode.REQUIRED) long cityId,
    @Schema(requiredMode = Schema.RequiredMode.REQUIRED) List<Week> weeks) {

  /**
   * @param locked BR-03: từ 00:00:00 ngày đầu tuần, tuần này và các tuần trước chỉ xem
   * @param slots 3 chỗ thường Dễ, Vừa, Khó; chỗ Bí mật khóa ở MVP nên không trả (BR-07)
   */
  public record Week(
      @Schema(requiredMode = Schema.RequiredMode.REQUIRED) long id,
      @Schema(requiredMode = Schema.RequiredMode.REQUIRED) int weekNo,
      @Schema(requiredMode = Schema.RequiredMode.REQUIRED) Instant startAt,
      @Schema(requiredMode = Schema.RequiredMode.REQUIRED) Instant endAt,
      @Schema(requiredMode = Schema.RequiredMode.REQUIRED) boolean locked,
      @Schema(requiredMode = Schema.RequiredMode.REQUIRED) List<Slot> slots) {}

  /**
   * @param slot EASY, MEDIUM, HARD
   * @param warning MSG-A05-05: chỗ còn trống khi đã gần tới giờ phát hành
   */
  public record Slot(
      @Schema(
              requiredMode = Schema.RequiredMode.REQUIRED,
              allowableValues = {"EASY", "MEDIUM", "HARD"})
          String slot,
      Mission mission,
      @Schema(requiredMode = Schema.RequiredMode.REQUIRED) boolean warning) {}

  /**
   * Nhiệm vụ đang nằm trong ô.
   *
   * @param placeable còn Sẵn sàng; nhiệm vụ đã lưu trữ ở tuần cũ không chép sang tuần khác được
   */
  public record Mission(
      @Schema(requiredMode = Schema.RequiredMode.REQUIRED) long id,
      @Schema(requiredMode = Schema.RequiredMode.REQUIRED) String code,
      @Schema(requiredMode = Schema.RequiredMode.REQUIRED) String title,
      @Schema(
              requiredMode = Schema.RequiredMode.REQUIRED,
              allowableValues = {"EASY", "MEDIUM", "HARD"})
          String difficulty,
      @Schema(requiredMode = Schema.RequiredMode.REQUIRED) int points,
      @Schema(requiredMode = Schema.RequiredMode.REQUIRED) boolean placeable) {}
}
