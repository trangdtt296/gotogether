package vn.gotogether.auth.dto.response;

import io.swagger.v3.oas.annotations.media.Schema;
import io.swagger.v3.oas.annotations.media.Schema.RequiredMode;
import java.util.List;

/** Giá trị cho các ô lọc của ADM-25, lấy từ nhật ký đang có. */
public record AuditLogFiltersResponse(
    @Schema(requiredMode = RequiredMode.REQUIRED) List<Account> accounts,
    @Schema(requiredMode = RequiredMode.REQUIRED) List<String> actions,
    @Schema(requiredMode = RequiredMode.REQUIRED) List<String> targetTypes) {

  @Schema(name = "AuditLogAccount")
  public record Account(
      @Schema(requiredMode = RequiredMode.REQUIRED) String id,
      @Schema(requiredMode = RequiredMode.REQUIRED) String email) {}
}
