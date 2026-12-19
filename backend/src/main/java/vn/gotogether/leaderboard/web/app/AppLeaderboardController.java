package vn.gotogether.leaderboard.web.app;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.leaderboard.dto.response.GroupRankResponse;
import vn.gotogether.leaderboard.dto.response.LeaderboardResponse;
import vn.gotogether.leaderboard.service.GroupRankService;
import vn.gotogether.leaderboard.service.LeaderboardService;
import vn.gotogether.shared.security.AuthenticatedAccess;
import vn.gotogether.shared.security.CurrentPrincipal;
import vn.gotogether.shared.web.ApiPaths;

@Tag(name = "App – Xếp hạng")
@RestController
@RequiredArgsConstructor
public class AppLeaderboardController {

  private final LeaderboardService leaderboards;
  private final GroupRankService groupRanks;

  @AuthenticatedAccess
  @Operation(summary = "Bảng xếp hạng (APP-27)")
  @GetMapping(ApiPaths.APP + "/leaderboard")
  public LeaderboardResponse leaderboard(
      @RequestParam(required = false) Long cityId, @RequestParam(required = false) Long seasonId) {
    return leaderboards.leaderboard(CurrentPrincipal.accountId(), cityId, seasonId);
  }

  @AuthenticatedAccess
  @Operation(summary = "Chi tiết hạng nhóm (APP-28)")
  @GetMapping(ApiPaths.APP + "/leaderboard/groups/{groupId}")
  public GroupRankResponse groupRank(
      @PathVariable long groupId, @RequestParam(required = false) Long seasonId) {
    return groupRanks.groupRank(CurrentPrincipal.accountId(), groupId, seasonId);
  }
}
