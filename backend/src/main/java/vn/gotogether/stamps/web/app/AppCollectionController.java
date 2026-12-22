package vn.gotogether.stamps.web.app;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.shared.security.AuthenticatedAccess;
import vn.gotogether.shared.security.CurrentPrincipal;
import vn.gotogether.shared.web.ApiPaths;
import vn.gotogether.stamps.dto.response.CityStampsResponse;
import vn.gotogether.stamps.dto.response.CollectionResponse;
import vn.gotogether.stamps.service.CityStampService;
import vn.gotogether.stamps.service.CollectionService;

@Tag(name = "App – Hộ chiếu")
@RestController
@RequiredArgsConstructor
public class AppCollectionController {

  private final CollectionService collection;
  private final CityStampService cityStamps;

  @AuthenticatedAccess
  @Operation(summary = "Bộ sưu tập của tôi (APP-26)")
  @GetMapping(ApiPaths.APP + "/me/collection")
  public CollectionResponse collection() {
    return collection.collection(CurrentPrincipal.accountId());
  }

  @AuthenticatedAccess
  @Operation(summary = "Tem của tôi ở một thành phố (APP-45)")
  @GetMapping(ApiPaths.APP + "/me/collection/cities/{cityId}")
  public CityStampsResponse cityStamps(
      @PathVariable long cityId, @RequestParam(required = false) Long seasonId) {
    return cityStamps.cityStamps(CurrentPrincipal.accountId(), cityId, seasonId);
  }
}
