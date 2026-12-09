package vn.gotogether.missions.web.admin;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.missions.dto.response.PlaceSearchResponse;
import vn.gotogether.missions.dto.response.PlaceSearchResponse.PlaceResponse;
import vn.gotogether.missions.service.MissionPlaceService;
import vn.gotogether.shared.error.NotFoundException;
import vn.gotogether.shared.security.CurrentPrincipal;
import vn.gotogether.shared.security.RequiresPermission;
import vn.gotogether.shared.web.ApiPaths;

/** ADM-04: tìm địa điểm theo tên. Vai trò Quản trị, Nội dung. */
@Tag(name = "Admin – Tạo / sửa nhiệm vụ")
@RestController
@RequiredArgsConstructor
@RequiresPermission("ADM-04")
public class MissionPlaceController {

  private static final String BASE = ApiPaths.ADMIN + "/missions/places";

  private final MissionPlaceService service;

  @Operation(summary = "Tìm địa điểm theo tên, ưu tiên vùng thành phố (ADM-04)")
  @GetMapping(BASE)
  public PlaceSearchResponse search(
      @RequestParam String q, @RequestParam(required = false) Long cityId) {
    return service.search(q, cityId, String.valueOf(CurrentPrincipal.accountId()));
  }

  @Operation(summary = "Tọa độ của một gợi ý chưa có tọa độ (ADM-04)")
  @GetMapping(BASE + "/{placeId}")
  public PlaceResponse detail(@PathVariable String placeId) {
    return service
        .detail(placeId)
        .orElseThrow(() -> new NotFoundException("Không có địa điểm " + placeId));
  }
}
