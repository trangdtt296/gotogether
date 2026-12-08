package vn.gotogether.seasons.dto.response;

import io.swagger.v3.oas.annotations.media.Schema;

/** Giá trị cho biểu mẫu tạo mùa. */
public record SeasonDefaultsResponse(
    @Schema(requiredMode = Schema.RequiredMode.REQUIRED) int defaultWeeks,
    @Schema(requiredMode = Schema.RequiredMode.REQUIRED) int minWeeks,
    @Schema(requiredMode = Schema.RequiredMode.REQUIRED) int maxWeeks) {}
