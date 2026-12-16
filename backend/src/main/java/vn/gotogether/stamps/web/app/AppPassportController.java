package vn.gotogether.stamps.web.app;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.shared.security.AuthenticatedAccess;
import vn.gotogether.shared.security.CurrentPrincipal;
import vn.gotogether.shared.web.ApiPaths;
import vn.gotogether.stamps.dto.response.PassportResponse;
import vn.gotogether.stamps.service.PassportService;

@Tag(name = "App – Hộ chiếu")
@RestController
@RequiredArgsConstructor
public class AppPassportController {

  private final PassportService passports;

  @AuthenticatedAccess
  @Operation(summary = "Hộ chiếu của tôi (APP-22)")
  @GetMapping(ApiPaths.APP + "/passport")
  public PassportResponse passport(
      @RequestParam(required = false) Long cityId, @RequestParam(required = false) Long seasonId) {
    return passports.passport(CurrentPrincipal.accountId(), cityId, seasonId);
  }
}
