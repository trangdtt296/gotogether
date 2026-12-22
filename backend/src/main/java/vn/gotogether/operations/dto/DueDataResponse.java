package vn.gotogether.operations.dto;

import io.swagger.v3.oas.annotations.media.Schema;
import java.time.Instant;

/**
 * Số bản ghi đến hạn (khi xem) hoặc đã dọn (sau khi bấm), ADM-22 BR-06. Thứ tự ứng với {a}, {b},
 * {c}, {d} của MSG-A22-09, MSG-A22-10.
 */
public record DueDataResponse(
    @Schema(requiredMode = Schema.RequiredMode.REQUIRED, description = "Tài khoản quá hạn xóa")
        long accounts,
    @Schema(
            requiredMode = Schema.RequiredMode.REQUIRED,
            description = "Nhật ký đăng nhập, mã OTP, phiên xác thực")
        long logs,
    @Schema(requiredMode = Schema.RequiredMode.REQUIRED, description = "Tọa độ check-in")
        long checkinLocations,
    @Schema(requiredMode = Schema.RequiredMode.REQUIRED, description = "Thông báo")
        long notifications,
    @Schema(description = "Lần dọn gần nhất") Instant lastRunAt) {

  public long total() {
    return accounts + logs + checkinLocations + notifications;
  }
}
