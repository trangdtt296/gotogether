package vn.gotogether.missions.dto.request;

import io.swagger.v3.oas.annotations.media.Schema;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.util.List;

/** Lưu lịch phát hành tuần (ADM-05 AC-03): các ô đã đổi của một mùa, một thành phố. */
public record SaveScheduleRequest(
    @NotNull Long seasonId,
    @NotNull Long cityId,
    @NotEmpty @Size(max = 1000) @Valid List<ScheduleChange> changes) {

  /** Một ô đổi nhiệm vụ; {@code missionId} rỗng = gỡ nhiệm vụ khỏi ô (AC-02). */
  public record ScheduleChange(
      @NotNull Long weekId,
      @NotNull @Schema(allowableValues = {"EASY", "MEDIUM", "HARD", "SECRET"}) String slot,
      Long missionId) {}
}
