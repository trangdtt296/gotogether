package vn.gotogether.proposals.web.app;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.proposals.dto.response.AppPin;
import vn.gotogether.proposals.dto.response.AppPlaceArea;
import vn.gotogether.proposals.dto.response.AppPlaceList;
import vn.gotogether.proposals.dto.response.AppPlaceList.AppPlace;
import vn.gotogether.proposals.service.PlacePickerService;
import vn.gotogether.shared.security.AuthenticatedAccess;
import vn.gotogether.shared.security.CurrentPrincipal;
import vn.gotogether.shared.web.ApiPaths;

@Tag(name = "App – Đề xuất")
@RestController
@RequiredArgsConstructor
public class AppPlaceController {

  private static final String BASE = ApiPaths.APP + "/places";

  private final PlacePickerService places;

  @AuthenticatedAccess
  @Operation(summary = "Vùng bản đồ của thành phố (APP-30)")
  @GetMapping(BASE + "/area")
  public AppPlaceArea area(@RequestParam long cityId) {
    return places.area(cityId);
  }

  @AuthenticatedAccess
  @Operation(summary = "Tìm địa điểm trong thành phố (APP-30)")
  @GetMapping(BASE + "/search")
  public AppPlaceList search(@RequestParam long cityId, @RequestParam String q) {
    return places.search(CurrentPrincipal.accountId(), cityId, q);
  }

  @AuthenticatedAccess
  @Operation(summary = "Tọa độ của một gợi ý chưa có tọa độ (APP-30)")
  @GetMapping(BASE + "/detail")
  public AppPlace detail(@RequestParam String id) {
    return places.detail(CurrentPrincipal.accountId(), id);
  }

  @AuthenticatedAccess
  @Operation(summary = "Địa chỉ của điểm dưới ghim (APP-30)")
  @GetMapping(BASE + "/pin")
  public AppPin pin(@RequestParam long cityId, @RequestParam double lat, @RequestParam double lng) {
    return places.pin(CurrentPrincipal.accountId(), cityId, lat, lng);
  }
}
