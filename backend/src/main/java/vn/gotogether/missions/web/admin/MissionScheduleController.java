package vn.gotogether.missions.web.admin;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.missions.dto.request.SaveScheduleRequest;
import vn.gotogether.missions.dto.response.ScheduleCandidateResponse;
import vn.gotogether.missions.dto.response.ScheduleGridResponse;
import vn.gotogether.missions.dto.response.ScheduleSeasonResponse;
import vn.gotogether.missions.service.MissionLibraryService.Actor;
import vn.gotogether.missions.service.MissionScheduleService;
import vn.gotogether.shared.security.CurrentPrincipal;
import vn.gotogether.shared.security.RequiresPermission;
import vn.gotogether.shared.web.ApiPaths;

/** ADM-05 Lịch phát hành tuần. Vai trò Quản trị, Nội dung. */
@Tag(name = "Admin – Lịch phát hành tuần")
@RestController
@RequiredArgsConstructor
@RequiresPermission("ADM-05")
public class MissionScheduleController {

  private static final String BASE = ApiPaths.ADMIN + "/schedule";

  private final MissionScheduleService service;

  @Operation(summary = "Các mùa để chọn (ADM-05 ô 1)")
  @GetMapping(BASE + "/seasons")
  public List<ScheduleSeasonResponse> seasons() {
    return service.seasons();
  }

  @Operation(summary = "Lưới tuần của một mùa cho một thành phố (ADM-05 luồng chính bước 1)")
  @GetMapping(BASE)
  public ScheduleGridResponse grid(@RequestParam long seasonId, @RequestParam long cityId) {
    return service.grid(seasonId, cityId);
  }

  @Operation(summary = "Nhiệm vụ Sẵn sàng của thành phố, có lọc (ADM-05 luồng chính bước 2)")
  @GetMapping(BASE + "/missions")
  public List<ScheduleCandidateResponse> candidates(
      @RequestParam long seasonId,
      @RequestParam long cityId,
      @RequestParam(required = false) String q,
      @RequestParam(required = false) String difficulty) {
    return service.candidates(
        seasonId,
        cityId,
        q == null || q.isBlank() ? null : q.trim(),
        difficulty == null || difficulty.isBlank() ? null : difficulty.trim());
  }

  @Operation(summary = "Lưu lịch: các ô đã đổi (ADM-05 AC-03, V-01, V-02, V-04, V-05, BR-06)")
  @PutMapping(BASE)
  public ScheduleGridResponse save(
      @Valid @RequestBody SaveScheduleRequest body, HttpServletRequest request) {
    return service.save(
        body,
        new Actor(
            String.valueOf(CurrentPrincipal.accountId()),
            CurrentPrincipal.adminRole().map(Enum::name).orElse(null),
            request.getRemoteAddr()));
  }
}
