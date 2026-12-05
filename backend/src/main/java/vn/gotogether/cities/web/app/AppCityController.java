package vn.gotogether.cities.web.app;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.cities.api.CityApi;
import vn.gotogether.cities.dto.response.CityResponse;
import vn.gotogether.shared.security.AuthenticatedAccess;
import vn.gotogether.shared.web.ApiPaths;

/** Danh mục thành phố cho app (ADM-18). */
@Tag(name = "App – Thành phố")
@RestController
@RequiredArgsConstructor
public class AppCityController {

  private final CityApi cities;

  @AuthenticatedAccess
  @Operation(summary = "Thành phố đang hoạt động, theo thứ tự hiển thị (APP-05 BR-04)")
  @GetMapping(ApiPaths.APP + "/cities")
  public List<CityResponse> listActive() {
    return cities.listActive().stream()
        .map(c -> new CityResponse(c.id(), c.code(), c.name(), c.shortName()))
        .toList();
  }
}
