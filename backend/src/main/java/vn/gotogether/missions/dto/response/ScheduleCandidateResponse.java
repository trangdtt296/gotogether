package vn.gotogether.missions.dto.response;

import io.swagger.v3.oas.annotations.media.Schema;
import java.util.List;

/**
 * Nhiệm vụ Sẵn sàng của thành phố, ở danh sách bên phải (ADM-05 luồng chính bước 2).
 *
 * @param address tên địa điểm; null với nhiệm vụ Tự do
 * @param scheduledWeekNos các tuần đã xếp nhiệm vụ này trong mùa đang chọn (chỉ để tham khảo, một
 *     nhiệm vụ được xếp nhiều lần); rỗng nếu chưa xếp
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
    @Schema(requiredMode = Schema.RequiredMode.REQUIRED) List<Integer> scheduledWeekNos) {}
