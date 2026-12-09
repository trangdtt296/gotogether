package vn.gotogether.missions.web.admin;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletRequest;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.missions.dto.request.SaveMissionRequest;
import vn.gotogether.missions.dto.response.MissionDetailResponse;
import vn.gotogether.missions.dto.response.MissionEditorOptionsResponse;
import vn.gotogether.missions.service.MissionEditorService;
import vn.gotogether.missions.service.MissionLibraryService.Actor;
import vn.gotogether.shared.security.CurrentPrincipal;
import vn.gotogether.shared.security.RequiresPermission;
import vn.gotogether.shared.web.ApiPaths;

/** ADM-04 Tạo / sửa nhiệm vụ. Vai trò Quản trị, Nội dung. */
@Tag(name = "Admin – Tạo / sửa nhiệm vụ")
@RestController
@RequiredArgsConstructor
@RequiresPermission("ADM-04")
public class MissionEditorController {

  private static final String BASE = ApiPaths.ADMIN + "/missions";

  private final MissionEditorService service;

  @Operation(summary = "Bán kính mặc định và giới hạn (ADM-04 BR-01)")
  @GetMapping(BASE + "/options")
  public MissionEditorOptionsResponse options() {
    return service.options();
  }

  @Operation(summary = "Mở một nhiệm vụ")
  @GetMapping(BASE + "/{id}")
  public MissionDetailResponse get(@PathVariable long id) {
    return service.get(id);
  }

  @Operation(summary = "Tạo nhiệm vụ: Lưu nháp hoặc Sẵn sàng (ADM-04 AC-01, AC-02)")
  @PostMapping(BASE)
  @ResponseStatus(HttpStatus.CREATED)
  public MissionDetailResponse create(
      @RequestBody SaveMissionRequest body, HttpServletRequest request) {
    return service.create(body, actor(request));
  }

  @Operation(summary = "Sửa nhiệm vụ (ADM-04 A2, BR-03, BR-05)")
  @PutMapping(BASE + "/{id}")
  public MissionDetailResponse update(
      @PathVariable long id, @RequestBody SaveMissionRequest body, HttpServletRequest request) {
    return service.update(id, body, actor(request));
  }

  private static Actor actor(HttpServletRequest request) {
    return new Actor(
        String.valueOf(CurrentPrincipal.accountId()),
        CurrentPrincipal.adminRole().map(Enum::name).orElse(null),
        request.getRemoteAddr());
  }
}
