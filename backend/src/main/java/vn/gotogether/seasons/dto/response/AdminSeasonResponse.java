package vn.gotogether.seasons.dto.response;

import io.swagger.v3.oas.annotations.media.Schema;
import java.time.Instant;
import java.time.LocalDate;
import vn.gotogether.seasons.domain.SeasonStatus;

/** Một dòng trong danh sách mùa (ADM-19). */
public record AdminSeasonResponse(
    @Schema(requiredMode = Schema.RequiredMode.REQUIRED) long id,
    @Schema(requiredMode = Schema.RequiredMode.REQUIRED) long cityId,
    @Schema(requiredMode = Schema.RequiredMode.REQUIRED) String cityName,
    @Schema(requiredMode = Schema.RequiredMode.REQUIRED) String name,
    @Schema(requiredMode = Schema.RequiredMode.REQUIRED) LocalDate startDate,
    @Schema(requiredMode = Schema.RequiredMode.REQUIRED) LocalDate endDate,
    @Schema(requiredMode = Schema.RequiredMode.REQUIRED) int weeks,
    @Schema(
            requiredMode = Schema.RequiredMode.REQUIRED,
            description = "Mùa đang chạy rút ngắn được tới số tuần này")
        int shortestWeeks,
    @Schema(requiredMode = Schema.RequiredMode.REQUIRED) SeasonStatus status,
    Instant finalizedAt,
    Instant posterOpenedAt,
    @Schema(
            requiredMode = Schema.RequiredMode.REQUIRED,
            description =
                "Đổi được ngày bắt đầu, số tuần: mùa Nháp, hoặc Sắp diễn ra chưa xếp lịch")
        boolean startDateEditable,
    @Schema(
            requiredMode = Schema.RequiredMode.REQUIRED,
            description = "Chờ chốt: đã kết thúc đủ 1 ngày, chưa chốt (BR-07, QĐ-82)")
        boolean finalizable) {}
