package vn.gotogether.moderation.web.admin;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletRequest;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.moderation.dto.response.DataExportRow;
import vn.gotogether.moderation.service.DataExportService;
import vn.gotogether.shared.security.RequiresPermission;
import vn.gotogether.shared.web.ApiPaths;
import vn.gotogether.shared.web.PageResponse;

/** ADM-16 tab "Yêu cầu bản sao dữ liệu". Quản trị và Kiểm duyệt đều gửi được (chốt 24/12/2026). */
@Tag(name = "Admin – Yêu cầu bản sao dữ liệu")
@RestController
@RequiredArgsConstructor
@RequiresPermission("ADM-16")
public class AdminDataExportController {

  private static final String BASE = ApiPaths.ADMIN + "/data-export-requests";

  private final DataExportService service;

  @Operation(summary = "Danh sách yêu cầu bản sao dữ liệu (ADM-16 luồng chính 4)")
  @GetMapping(BASE)
  public PageResponse<DataExportRow> dataExportRequests(
      @RequestParam(defaultValue = "true") boolean pendingOnly,
      @RequestParam(defaultValue = "1") int page,
      @RequestParam(defaultValue = "10") int size) {
    return service.search(pendingOnly, page, size);
  }

  @Operation(summary = "Tạo tệp và gửi link tải qua email (ADM-16 AC-04)")
  @PostMapping(BASE + "/{requestId}/send")
  @ResponseStatus(HttpStatus.NO_CONTENT)
  public void sendDataExport(@PathVariable long requestId, HttpServletRequest request) {
    service.send(requestId, AdminUserController.actor(request));
  }
}
