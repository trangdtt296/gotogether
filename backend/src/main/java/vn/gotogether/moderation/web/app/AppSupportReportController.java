package vn.gotogether.moderation.web.app;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.moderation.dto.request.SupportReportForm;
import vn.gotogether.moderation.dto.response.MySupportReports;
import vn.gotogether.moderation.dto.response.SupportReportCreated;
import vn.gotogether.moderation.service.SupportReportService;
import vn.gotogether.shared.security.AuthenticatedAccess;
import vn.gotogether.shared.security.CurrentPrincipal;
import vn.gotogether.shared.web.ApiPaths;

@Tag(name = "App – Hỗ trợ")
@RestController
@RequiredArgsConstructor
public class AppSupportReportController {

  private static final String BASE = ApiPaths.APP + "/support-reports";

  private final SupportReportService reports;

  @AuthenticatedAccess
  @Operation(summary = "Báo cáo của tôi (APP-43 A3)")
  @GetMapping(BASE)
  public MySupportReports mySupportReports() {
    return reports.mine(CurrentPrincipal.accountId());
  }

  @AuthenticatedAccess
  @Operation(summary = "Gửi báo cáo sự cố và hỗ trợ (APP-43 AC-04)")
  @PostMapping(path = BASE, consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
  @ResponseStatus(HttpStatus.CREATED)
  public SupportReportCreated submitSupportReport(@Valid @ModelAttribute SupportReportForm form) {
    return new SupportReportCreated(reports.submit(CurrentPrincipal.accountId(), form));
  }
}
