package vn.gotogether.operations.dto;

import io.swagger.v3.oas.annotations.media.Schema;

/** Ô “Việc cần làm” ở ADM-02 (BR-06, QĐ-82). */
public record AdminTodoResponse(
    @Schema(requiredMode = Schema.RequiredMode.REQUIRED, description = "Mùa chờ chốt (ADM-19)")
        long seasonsToFinalize,
    @Schema(requiredMode = Schema.RequiredMode.REQUIRED, description = "Tài khoản quá hạn xóa")
        long accountsDue,
    @Schema(
            requiredMode = Schema.RequiredMode.REQUIRED,
            description = "Có dữ liệu quá thời hạn lưu (nhật ký, tọa độ, thông báo)")
        boolean dataDue) {}
