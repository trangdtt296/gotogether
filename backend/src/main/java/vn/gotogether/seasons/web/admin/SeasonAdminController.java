package vn.gotogether.seasons.web.admin;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.seasons.dto.request.SaveSeasonRequest;
import vn.gotogether.seasons.dto.response.AdminSeasonResponse;
import vn.gotogether.seasons.dto.response.SeasonDefaultsResponse;
import vn.gotogether.seasons.service.SeasonAdminService;
import vn.gotogether.seasons.service.SeasonAdminService.Actor;
import vn.gotogether.shared.security.CurrentPrincipal;
import vn.gotogether.shared.security.RequiresPermission;
import vn.gotogether.shared.web.ApiPaths;

/** ADM-19 Mùa chơi: chỉ vai trò Quản trị. */
@Tag(name = "Admin – Mùa chơi")
@RestController
@RequiredArgsConstructor
@RequiresPermission("ADM-19")
public class SeasonAdminController {

  private static final String BASE = ApiPaths.ADMIN + "/seasons";

  private final SeasonAdminService service;

  @Operation(summary = "Danh sách mùa, mới nhất trước (ADM-19 luồng chính)")
  @GetMapping(BASE)
  public List<AdminSeasonResponse> list() {
    return service.list();
  }

  @Operation(summary = "Số tuần mặc định và giới hạn cho biểu mẫu tạo mùa")
  @GetMapping(BASE + "/defaults")
  public SeasonDefaultsResponse defaults() {
    return service.defaults();
  }

  @Operation(summary = "Tạo mùa (ADM-19 AC-01, V-01)")
  @PostMapping(BASE)
  @ResponseStatus(HttpStatus.CREATED)
  public AdminSeasonResponse create(
      @Valid @RequestBody SaveSeasonRequest body, HttpServletRequest request) {
    return service.create(body, actor(request));
  }

  @Operation(summary = "Công bố mùa Nháp (ADM-19)")
  @PostMapping(BASE + "/{id}/publish")
  public AdminSeasonResponse publish(@PathVariable long id, HttpServletRequest request) {
    return service.publish(id, actor(request));
  }

  @Operation(summary = "Hủy mùa Sắp diễn ra (ADM-19)")
  @PostMapping(BASE + "/{id}/cancel")
  public AdminSeasonResponse cancel(@PathVariable long id, HttpServletRequest request) {
    return service.cancel(id, actor(request));
  }

  @Operation(summary = "Sửa mùa Sắp diễn ra, hoặc rút ngắn mùa Đang chạy (ADM-19 AC-04)")
  @PutMapping(BASE + "/{id}")
  public AdminSeasonResponse update(
      @PathVariable long id,
      @Valid @RequestBody SaveSeasonRequest body,
      HttpServletRequest request) {
    return service.update(id, body, actor(request));
  }

  @Operation(summary = "Xóa mùa Sắp diễn ra (ADM-19 AC-05)")
  @DeleteMapping(BASE + "/{id}")
  @ResponseStatus(HttpStatus.NO_CONTENT)
  public void delete(@PathVariable long id, HttpServletRequest request) {
    service.delete(id, actor(request));
  }

  @Operation(summary = "Chốt bảng xếp hạng (ADM-19 AC-02, BR-03)")
  @PostMapping(BASE + "/{id}/finalize")
  public AdminSeasonResponse finalizeRanking(@PathVariable long id, HttpServletRequest request) {
    return service.finalizeRanking(id, actor(request));
  }

  @Operation(summary = "Mở poster cuối mùa (ADM-19 AC-03)")
  @PostMapping(BASE + "/{id}/open-poster")
  public AdminSeasonResponse openPoster(@PathVariable long id, HttpServletRequest request) {
    return service.openPoster(id, actor(request));
  }

  private static Actor actor(HttpServletRequest request) {
    return new Actor(
        String.valueOf(CurrentPrincipal.accountId()),
        CurrentPrincipal.adminRole().map(Enum::name).orElse(null),
        request.getRemoteAddr());
  }
}
