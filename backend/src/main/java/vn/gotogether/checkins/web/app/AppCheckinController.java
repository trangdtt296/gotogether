package vn.gotogether.checkins.web.app;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RequestPart;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;
import vn.gotogether.checkins.dto.request.CheckinRequest;
import vn.gotogether.checkins.dto.response.CheckinResponse;
import vn.gotogether.checkins.dto.response.SubmitResponse;
import vn.gotogether.checkins.service.CheckinService;
import vn.gotogether.checkins.service.SubmitService;
import vn.gotogether.shared.security.AuthenticatedAccess;
import vn.gotogether.shared.security.CurrentPrincipal;
import vn.gotogether.shared.web.ApiPaths;

/** Check-in nhiệm vụ trong app (APP-17). */
@Tag(name = "App – Check-in")
@RestController
@RequiredArgsConstructor
public class AppCheckinController {

  private final CheckinService checkins;
  private final SubmitService submissions;

  @AuthenticatedAccess
  @Operation(summary = "Check-in nhiệm vụ (APP-17 AC-01)")
  @PostMapping(ApiPaths.APP + "/missions/{missionId}/checkin")
  public CheckinResponse checkin(@PathVariable long missionId, @RequestBody CheckinRequest body) {
    return checkins.checkin(CurrentPrincipal.accountId(), missionId, body);
  }

  @AuthenticatedAccess
  @Operation(summary = "Gửi ảnh kép để hoàn thành nhiệm vụ (APP-19 AC-01)")
  @PostMapping(ApiPaths.APP + "/attempts/{attemptId}/submit")
  public SubmitResponse submit(
      @PathVariable long attemptId,
      @RequestPart("photo") MultipartFile photo,
      @RequestParam("faceCount") Integer faceCount) {
    return submissions.submit(CurrentPrincipal.accountId(), attemptId, photo, faceCount);
  }
}
