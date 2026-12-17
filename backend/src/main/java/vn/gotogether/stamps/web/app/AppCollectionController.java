package vn.gotogether.stamps.web.app;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.shared.security.AuthenticatedAccess;
import vn.gotogether.shared.security.CurrentPrincipal;
import vn.gotogether.shared.web.ApiPaths;
import vn.gotogether.stamps.dto.response.CollectionResponse;
import vn.gotogether.stamps.service.CollectionService;

@Tag(name = "App – Hộ chiếu")
@RestController
@RequiredArgsConstructor
public class AppCollectionController {

  private final CollectionService collection;

  @AuthenticatedAccess
  @Operation(summary = "Bộ sưu tập của tôi (APP-26)")
  @GetMapping(ApiPaths.APP + "/me/collection")
  public CollectionResponse collection() {
    return collection.collection(CurrentPrincipal.accountId());
  }
}
