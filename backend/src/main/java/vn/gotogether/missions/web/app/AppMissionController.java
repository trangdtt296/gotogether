package vn.gotogether.missions.web.app;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.missions.dto.response.AppMissionResponse;
import vn.gotogether.missions.service.MissionDetailService;
import vn.gotogether.shared.security.AuthenticatedAccess;
import vn.gotogether.shared.security.CurrentPrincipal;
import vn.gotogether.shared.web.ApiPaths;

/** Nhiệm vụ trong app (APP-09). */
@Tag(name = "App – Nhiệm vụ")
@RestController
@RequiredArgsConstructor
public class AppMissionController {

  private final MissionDetailService detail;

  @AuthenticatedAccess
  @Operation(summary = "Chi tiết nhiệm vụ (APP-09)")
  @GetMapping(ApiPaths.APP + "/missions/{missionId}")
  public AppMissionResponse detail(@PathVariable long missionId) {
    return detail.load(CurrentPrincipal.accountId(), missionId);
  }
}
