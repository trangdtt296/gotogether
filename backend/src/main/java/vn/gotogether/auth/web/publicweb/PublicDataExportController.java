package vn.gotogether.auth.web.publicweb;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.auth.dto.request.WebDeletionCodeRequest;
import vn.gotogether.auth.dto.request.WebDeletionVerifyRequest;
import vn.gotogether.auth.dto.response.WebDataExportResult;
import vn.gotogether.auth.dto.response.WebDeletionCodeResponse;
import vn.gotogether.auth.service.account.WebDataExportService;
import vn.gotogether.shared.security.PublicAccess;
import vn.gotogether.shared.web.ApiPaths;

/** Trang công khai yêu cầu bản sao dữ liệu cá nhân (ADM-24 A2). */
@Tag(name = "Trang công khai – Bản sao dữ liệu")
@RestController
@RequiredArgsConstructor
public class PublicDataExportController {

  private static final String BASE = ApiPaths.PUBLIC + "/data-export";

  private final WebDataExportService exports;

  @PublicAccess
  @Operation(summary = "Gửi mã xác nhận để yêu cầu bản sao dữ liệu (ADM-24 A2)")
  @PostMapping(BASE + "/code")
  public WebDeletionCodeResponse sendDataExportCode(
      @Valid @RequestBody WebDeletionCodeRequest body, HttpServletRequest request) {
    return WebDeletionCodeResponse.of(
        exports.sendCode(body.email(), PublicAccountDeletionController.context(request)));
  }

  @PublicAccess
  @Operation(summary = "Kiểm tra mã và nhận yêu cầu bản sao dữ liệu (ADM-24 A2)")
  @PostMapping(BASE + "/verify")
  public WebDataExportResult requestDataExport(
      @Valid @RequestBody WebDeletionVerifyRequest body, HttpServletRequest request) {
    return new WebDataExportResult(
        exports.request(
            body.email(), body.code(), PublicAccountDeletionController.context(request)));
  }
}
