package vn.gotogether.auth.web.admin;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletRequest;
import java.nio.charset.StandardCharsets;
import java.time.LocalDate;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ContentDisposition;
import org.springframework.http.HttpHeaders;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.auth.dto.response.AuditLogFiltersResponse;
import vn.gotogether.auth.dto.response.AuditLogResponse;
import vn.gotogether.auth.service.admin.AuditLogService;
import vn.gotogether.auth.service.admin.AuditLogService.Filter;
import vn.gotogether.shared.security.CurrentPrincipal;
import vn.gotogether.shared.security.RequiresPermission;
import vn.gotogether.shared.web.ApiPaths;
import vn.gotogether.shared.web.PageResponse;

/** ADM-25 Nhật ký quản trị: chỉ vai trò Quản trị (BR-04), không có API sửa / xóa (BR-01). */
@Tag(name = "Admin – Nhật ký quản trị")
@RestController
@RequiredArgsConstructor
@RequiresPermission("ADM-25")
public class AuditLogAdminController {

  private static final String BASE = ApiPaths.ADMIN + "/audit-logs";

  private final AuditLogService service;

  @Operation(summary = "Bảng nhật ký, mới nhất trên cùng (ADM-25 luồng chính, V-01)")
  @GetMapping(BASE)
  public PageResponse<AuditLogResponse> search(
      @RequestParam(required = false) LocalDate from,
      @RequestParam(required = false) LocalDate to,
      @RequestParam(required = false) String actorId,
      @RequestParam(required = false) String role,
      @RequestParam(required = false) String action,
      @RequestParam(required = false) String targetType,
      @RequestParam(required = false) String targetId,
      @RequestParam(defaultValue = "1") int page,
      @RequestParam(defaultValue = "20") int size) {
    return service.search(
        new Filter(from, to, actorId, role, action, targetType, targetId), page, size);
  }

  @Operation(summary = "Giá trị cho các ô lọc (ADM-25 luồng chính bước 2)")
  @GetMapping(BASE + "/filters")
  public AuditLogFiltersResponse filters() {
    return service.filters();
  }

  @Operation(summary = "Xuất CSV các dòng đang lọc (ADM-25 A2, AC-03)")
  @GetMapping(value = BASE + "/export", produces = "text/csv")
  public ResponseEntity<byte[]> export(
      @RequestParam(required = false) LocalDate from,
      @RequestParam(required = false) LocalDate to,
      @RequestParam(required = false) String actorId,
      @RequestParam(required = false) String role,
      @RequestParam(required = false) String action,
      @RequestParam(required = false) String targetType,
      @RequestParam(required = false) String targetId,
      HttpServletRequest request) {
    String csv =
        service.export(
            new Filter(from, to, actorId, role, action, targetType, targetId),
            String.valueOf(CurrentPrincipal.accountId()),
            CurrentPrincipal.adminRole().map(Enum::name).orElse(null),
            request.getRemoteAddr());
    return ResponseEntity.ok()
        .header(
            HttpHeaders.CONTENT_DISPOSITION,
            ContentDisposition.attachment().filename("audit-log.csv").build().toString())
        .header(HttpHeaders.CONTENT_TYPE, "text/csv; charset=utf-8")
        .body(csv.getBytes(StandardCharsets.UTF_8));
  }
}
