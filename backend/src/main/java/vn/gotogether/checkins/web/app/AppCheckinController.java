package vn.gotogether.checkins.web.app;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.checkins.dto.request.CheckinRequest;
import vn.gotogether.checkins.dto.response.CheckinResponse;
import vn.gotogether.checkins.service.CheckinService;
import vn.gotogether.shared.security.AuthenticatedAccess;
import vn.gotogether.shared.security.CurrentPrincipal;
import vn.gotogether.shared.web.ApiPaths;

/** Check-in nhiệm vụ trong app (APP-17). */
@Tag(name = "App – Check-in")
@RestController
@RequiredArgsConstructor
public class AppCheckinController {

  private final CheckinService checkins;

  @AuthenticatedAccess
  @Operation(summary = "Check-in nhiệm vụ (APP-17 AC-01)")
  @PostMapping(ApiPaths.APP + "/missions/{missionId}/checkin")
  public CheckinResponse checkin(@PathVariable long missionId, @RequestBody CheckinRequest body) {
    return checkins.checkin(CurrentPrincipal.accountId(), missionId, body);
  }
}
