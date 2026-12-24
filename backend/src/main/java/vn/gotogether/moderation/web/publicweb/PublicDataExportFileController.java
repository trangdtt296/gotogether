package vn.gotogether.moderation.web.publicweb;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import java.nio.charset.StandardCharsets;
import lombok.RequiredArgsConstructor;
import org.springframework.http.CacheControl;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.moderation.dto.request.DataExportDownloadRequest;
import vn.gotogether.moderation.service.DataExportService;
import vn.gotogether.shared.security.PublicAccess;
import vn.gotogether.shared.web.ApiPaths;

@Tag(name = "Trang công khai – Bản sao dữ liệu")
@RestController
@RequiredArgsConstructor
public class PublicDataExportFileController {

  private final DataExportService exports;

  @PublicAccess
  @Operation(summary = "Tải bản sao dữ liệu bằng mã trong link gửi qua email (ADM-24 AC-03)")
  @PostMapping(ApiPaths.PUBLIC + "/data-export/file")
  public ResponseEntity<byte[]> downloadDataExport(
      @Valid @RequestBody DataExportDownloadRequest body) {
    return ResponseEntity.ok()
        .contentType(new MediaType(MediaType.TEXT_HTML, StandardCharsets.UTF_8))
        .cacheControl(CacheControl.noStore())
        .header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=\"gotogether-data.html\"")
        .body(exports.download(body.token()).getBytes(StandardCharsets.UTF_8));
  }
}
