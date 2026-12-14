package vn.gotogether.missions.dto.response;

import io.swagger.v3.oas.annotations.media.Schema;
import java.time.LocalDate;

/** Một mùa trong ô "Chọn mùa" của ADM-05. */
public record ScheduleSeasonResponse(
    @Schema(requiredMode = Schema.RequiredMode.REQUIRED) long id,
    @Schema(requiredMode = Schema.RequiredMode.REQUIRED) long cityId,
    @Schema(requiredMode = Schema.RequiredMode.REQUIRED) String name,
    @Schema(requiredMode = Schema.RequiredMode.REQUIRED) LocalDate startDate,
    @Schema(requiredMode = Schema.RequiredMode.REQUIRED) LocalDate endDate,
    @Schema(requiredMode = Schema.RequiredMode.REQUIRED) int weeks,
    @Schema(
            requiredMode = Schema.RequiredMode.REQUIRED,
            allowableValues = {"DRAFT", "UPCOMING", "RUNNING", "ENDED", "FINALIZED"})
        String status) {}
