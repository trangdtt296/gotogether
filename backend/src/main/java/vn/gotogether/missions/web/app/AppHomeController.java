package vn.gotogether.missions.web.app;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.missions.dto.response.HomeCityListResponse;
import vn.gotogether.missions.dto.response.HomeResponse;
import vn.gotogether.missions.service.HomeService;
import vn.gotogether.shared.security.AuthenticatedAccess;
import vn.gotogether.shared.security.CurrentPrincipal;
import vn.gotogether.shared.web.ApiPaths;

/** Trang chủ của app (APP-07). */
@Tag(name = "App – Trang chủ")
@RestController
@RequiredArgsConstructor
public class AppHomeController {

  private final HomeService home;

  @AuthenticatedAccess
  @Operation(summary = "Dữ liệu Trang chủ (APP-07)")
  @GetMapping(ApiPaths.APP + "/home")
  public HomeResponse home(
      @RequestParam(required = false) Long cityId,
      @RequestParam(required = false) Double latitude,
      @RequestParam(required = false) Double longitude) {
    return home.load(CurrentPrincipal.accountId(), cityId, latitude, longitude);
  }

  @AuthenticatedAccess
  @Operation(summary = "Danh sách thành phố để đổi (APP-08)")
  @GetMapping(ApiPaths.APP + "/home/cities")
  public HomeCityListResponse cities(
      @RequestParam(required = false) Double latitude,
      @RequestParam(required = false) Double longitude) {
    return home.cityOptions(latitude, longitude);
  }
}
