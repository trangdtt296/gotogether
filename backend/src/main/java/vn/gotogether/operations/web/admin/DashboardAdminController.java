package vn.gotogether.operations.web.admin;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import java.time.YearMonth;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ContentDisposition;
import org.springframework.http.HttpHeaders;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.operations.dto.DashboardResponse;
import vn.gotogether.operations.service.DashboardExport;
import vn.gotogether.operations.service.DashboardService;
import vn.gotogether.shared.analytics.ServerEvents;
import vn.gotogether.shared.security.RequiresPermission;
import vn.gotogether.shared.web.ApiPaths;

/** ADM-02 Dashboard go/kill. Quản trị đầy đủ; Nội dung, Kiểm duyệt chỉ xem (ADM-02:VIEW). */
@Tag(name = "Admin – Dashboard")
@RestController
@RequiredArgsConstructor
public class DashboardAdminController {

  private static final String XLSX =
      "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet";

  private final DashboardService service;
  private final DashboardExport export;

  @Operation(summary = "Số liệu dashboard theo thành phố, mùa, tháng (ADM-02)")
  @GetMapping(ApiPaths.ADMIN + "/dashboard")
  @RequiresPermission({"ADM-02", "ADM-02:VIEW"})
  public DashboardResponse dashboard(
      @RequestParam(required = false) Long cityId,
      @RequestParam(required = false) Long seasonId,
      @RequestParam(required = false) YearMonth month) {
    DashboardResponse d = service.dashboard(cityId, seasonId, month);
    ServerEvents.record(
        "dashboard_view", "city", d.cityId(), "season", d.seasonId(), "month", d.month());
    return d;
  }

  @Operation(summary = "Xuất Excel các chỉ số đang lọc (ADM-02 A1, AC-03)")
  @GetMapping(value = ApiPaths.ADMIN + "/dashboard/export", produces = XLSX)
  @RequiresPermission("ADM-02")
  public ResponseEntity<byte[]> export(
      @RequestParam(required = false) Long cityId,
      @RequestParam(required = false) Long seasonId,
      @RequestParam(required = false) YearMonth month) {
    DashboardResponse d = service.dashboard(cityId, seasonId, month);
    return ResponseEntity.ok()
        .header(
            HttpHeaders.CONTENT_DISPOSITION,
            ContentDisposition.attachment()
                .filename("gotogether-dashboard-" + d.month() + ".xlsx")
                .build()
                .toString())
        .header(HttpHeaders.CONTENT_TYPE, XLSX)
        .body(export.xlsx(d));
  }
}
