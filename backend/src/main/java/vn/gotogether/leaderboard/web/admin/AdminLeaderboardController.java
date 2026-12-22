package vn.gotogether.leaderboard.web.admin;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.leaderboard.dto.response.AdminLeaderboardResponse;
import vn.gotogether.leaderboard.service.AdminLeaderboardService;
import vn.gotogether.shared.security.RequiresPermission;
import vn.gotogether.shared.web.ApiPaths;

/** ADM-27 Bảng xếp hạng. Vai trò Quản trị, Kiểm duyệt (AT-04). */
@Tag(name = "Admin – Xếp hạng")
@RestController
@RequiredArgsConstructor
@RequiresPermission("ADM-27")
public class AdminLeaderboardController {

  private final AdminLeaderboardService service;

  @Operation(summary = "Bảng xếp hạng theo thành phố và mùa, kèm thành viên (ADM-27)")
  @GetMapping(ApiPaths.ADMIN + "/leaderboard")
  public AdminLeaderboardResponse leaderboard(
      @RequestParam(required = false) Long cityId,
      @RequestParam(required = false) Long seasonId,
      @RequestParam(defaultValue = "1") int page,
      @RequestParam(defaultValue = "10") int size) {
    return service.leaderboard(cityId, seasonId, page, size);
  }
}
