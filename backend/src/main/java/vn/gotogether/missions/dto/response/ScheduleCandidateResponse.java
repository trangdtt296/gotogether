package vn.gotogether.missions.dto.response;

import io.swagger.v3.oas.annotations.media.Schema;

/**
 * Nhiệm vụ Sẵn sàng của thành phố, ở danh sách bên phải (ADM-05 luồng chính bước 2).
 *
 * @param address tên địa điểm; null với nhiệm vụ Tự do
 * @param scheduledWeekNo tuần đã xếp nhiệm vụ này trong mùa đang chọn (BR-04); null nếu chưa xếp
 */
public record ScheduleCandidateResponse(
    @Schema(requiredMode = Schema.RequiredMode.REQUIRED) long id,
    @Schema(requiredMode = Schema.RequiredMode.REQUIRED) String code,
    @Schema(requiredMode = Schema.RequiredMode.REQUIRED) String title,
    String address,
    @Schema(
            requiredMode = Schema.RequiredMode.REQUIRED,
            allowableValues = {"EASY", "MEDIUM", "HARD"})
        String difficulty,
    @Schema(requiredMode = Schema.RequiredMode.REQUIRED) int points,
    Integer scheduledWeekNo) {}
