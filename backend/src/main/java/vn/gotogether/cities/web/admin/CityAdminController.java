package vn.gotogether.cities.web.admin;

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
import vn.gotogether.cities.dto.request.CreateCityRequest;
import vn.gotogether.cities.dto.request.SaveCityBoundaryRequest;
import vn.gotogether.cities.dto.request.UpdateCityRequest;
import vn.gotogether.cities.dto.response.AdminCityDetailResponse;
import vn.gotogether.cities.dto.response.AdminCityResponse;
import vn.gotogether.cities.service.CityAdminService;
import vn.gotogether.cities.service.CityAdminService.Actor;
import vn.gotogether.shared.security.CurrentPrincipal;
import vn.gotogether.shared.security.RequiresPermission;
import vn.gotogether.shared.web.ApiPaths;

/**
 * ADM-18 Danh mục: thành phố và vùng địa lý. Vai trò Quản trị sửa được (ADM-18), Nội dung chỉ xem
 * (ADM-18:VIEW).
 */
@Tag(name = "Admin – Danh mục thành phố")
@RestController
@RequiredArgsConstructor
@RequiresPermission("ADM-18")
public class CityAdminController {

  private static final String BASE = ApiPaths.ADMIN + "/cities";

  private final CityAdminService service;

  @RequiresPermission({"ADM-18", "ADM-18:VIEW"})
  @Operation(summary = "Bảng thành phố kèm số nhiệm vụ, số nhóm (ADM-18 luồng chính, BR-02)")
  @GetMapping(BASE)
  public List<AdminCityResponse> list() {
    return service.list();
  }

  @RequiresPermission({"ADM-18", "ADM-18:VIEW"})
  @Operation(summary = "Chi tiết thành phố kèm vùng địa lý (ADM-18)")
  @GetMapping(BASE + "/{id}")
  public AdminCityDetailResponse detail(@PathVariable long id) {
    return service.detail(id);
  }

  @Operation(summary = "Thêm thành phố, trạng thái Tạm ẩn (ADM-18 A1, V-02)")
  @PostMapping(BASE)
  @ResponseStatus(HttpStatus.CREATED)
  public AdminCityDetailResponse create(
      @Valid @RequestBody CreateCityRequest body, HttpServletRequest request) {
    return service.create(body, actor(request));
  }

  @Operation(summary = "Sửa tên, tên ngắn, thứ tự, trạng thái (ADM-18 V-02, BR-02)")
  @PutMapping(BASE + "/{id}")
  public AdminCityDetailResponse update(
      @PathVariable long id,
      @Valid @RequestBody UpdateCityRequest body,
      HttpServletRequest request) {
    return service.update(id, body, actor(request));
  }

  @Operation(summary = "Lưu vùng địa lý (ADM-18 AC-01, V-01, BR-01, BR-03)")
  @PutMapping(BASE + "/{id}/boundary")
  public AdminCityDetailResponse saveBoundary(
      @PathVariable long id,
      @Valid @RequestBody SaveCityBoundaryRequest body,
      HttpServletRequest request) {
    return service.saveBoundary(id, body, actor(request));
  }

  @Operation(summary = "Xóa thành phố chưa có nhóm, nhiệm vụ, người chơi (ADM-18 BR-02)")
  @DeleteMapping(BASE + "/{id}")
  @ResponseStatus(HttpStatus.NO_CONTENT)
  public void delete(@PathVariable long id, HttpServletRequest request) {
    service.delete(id, actor(request));
  }

  private static Actor actor(HttpServletRequest request) {
    return new Actor(
        String.valueOf(CurrentPrincipal.accountId()),
        CurrentPrincipal.adminRole().map(Enum::name).orElse(null),
        request.getRemoteAddr());
  }
}
