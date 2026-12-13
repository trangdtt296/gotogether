package vn.gotogether.groups.web.app;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.groups.dto.response.MyGroupsResponse;
import vn.gotogether.groups.service.MyGroupService;
import vn.gotogether.shared.security.AuthenticatedAccess;
import vn.gotogether.shared.security.CurrentPrincipal;
import vn.gotogether.shared.web.ApiPaths;

/** Nhóm của người đang đăng nhập (APP-11). */
@Tag(name = "App – Nhóm")
@RestController
@RequiredArgsConstructor
@AuthenticatedAccess
public class AppGroupController {

  private final MyGroupService groups;

  @Operation(summary = "Nhóm đang tham gia, kèm tiến độ tuần, điểm và hạng mùa (APP-11)")
  @GetMapping(ApiPaths.APP + "/me/groups")
  public MyGroupsResponse myGroups() {
    return groups.list(CurrentPrincipal.accountId());
  }
}
