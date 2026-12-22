package vn.gotogether.missions.web.admin;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.missions.dto.request.CloneMissionRequest;
import vn.gotogether.missions.dto.request.MissionFilter;
import vn.gotogether.missions.dto.response.AdminMissionResponse;
import vn.gotogether.missions.service.MissionLibraryService;
import vn.gotogether.missions.service.MissionLibraryService.Actor;
import vn.gotogether.shared.security.CurrentPrincipal;
import vn.gotogether.shared.security.RequiresPermission;
import vn.gotogether.shared.web.ApiPaths;
import vn.gotogether.shared.web.PageResponse;

/** ADM-03 Kho nhiệm vụ. Vai trò Quản trị, Nội dung. */
@Tag(name = "Admin – Kho nhiệm vụ")
@RestController
@RequiredArgsConstructor
@RequiresPermission("ADM-03")
public class MissionAdminController {

  private static final String BASE = ApiPaths.ADMIN + "/missions";

  private final MissionLibraryService service;

  @Operation(summary = "Bảng nhiệm vụ có lọc, tìm theo tên hoặc mã (ADM-03 luồng chính, BR-05)")
  @GetMapping(BASE)
  public PageResponse<AdminMissionResponse> search(
      @RequestParam(required = false) String q,
      @RequestParam(required = false) Long cityId,
      @RequestParam(required = false) String type,
      @RequestParam(required = false) String difficulty,
      @RequestParam(required = false) String source,
      @RequestParam(required = false) String status,
      @RequestParam(required = false) String sort,
      @RequestParam(defaultValue = "1") int page,
      @RequestParam(defaultValue = "20") int size) {
    MissionFilter filter =
        new MissionFilter(
            blankToNull(q),
            cityId,
            blankToNull(type),
            blankToNull(difficulty),
            blankToNull(source),
            blankToNull(status));
    return service.search(filter, sort, page, size);
  }

  @Operation(summary = "Nhân bản sang một thành phố bất kỳ, thành bản Nháp mới (ADM-03 A1, BR-01)")
  @PostMapping(BASE + "/{id}/clone")
  @ResponseStatus(HttpStatus.CREATED)
  public AdminMissionResponse cloneToCity(
      @PathVariable long id,
      @Valid @RequestBody CloneMissionRequest body,
      HttpServletRequest request) {
    return service.cloneToCity(id, body.cityId(), actor(request));
  }

  @Operation(summary = "Xóa nhiệm vụ chưa từng xếp lịch (ADM-03 A2, V-01, BR-03)")
  @DeleteMapping(BASE + "/{id}")
  @ResponseStatus(HttpStatus.NO_CONTENT)
  public void delete(@PathVariable long id, HttpServletRequest request) {
    service.delete(id, actor(request));
  }

  private static String blankToNull(String value) {
    return value == null || value.isBlank() ? null : value.trim();
  }

  private static Actor actor(HttpServletRequest request) {
    return new Actor(
        String.valueOf(CurrentPrincipal.accountId()),
        CurrentPrincipal.adminRole().map(Enum::name).orElse(null),
        request.getRemoteAddr());
  }
}
