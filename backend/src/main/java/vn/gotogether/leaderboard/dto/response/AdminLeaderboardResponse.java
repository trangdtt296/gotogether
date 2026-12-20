package vn.gotogether.leaderboard.dto.response;

import io.swagger.v3.oas.annotations.media.Schema;
import java.util.List;

/**
 * Bảng xếp hạng một mùa cho Web admin (ADM-27).
 *
 * @param cityId {@code null} khi chưa có thành phố nào
 * @param seasonId {@code null} khi thành phố chưa có mùa nào để xem (E2)
 * @param settling mùa đã kết thúc, đang chốt kết quả (BR-07)
 * @param totalItems số nhóm đã chơi, bằng số dòng của cả bảng (BR-04)
 */
public record AdminLeaderboardResponse(
    Long cityId,
    @Schema(requiredMode = Schema.RequiredMode.REQUIRED) List<AdminLeaderboardCity> cities,
    Long seasonId,
    @Schema(requiredMode = Schema.RequiredMode.REQUIRED) List<AdminLeaderboardSeason> seasons,
    @Schema(requiredMode = Schema.RequiredMode.REQUIRED) boolean settling,
    @Schema(requiredMode = Schema.RequiredMode.REQUIRED) List<AdminLeaderboardEntry> items,
    @Schema(requiredMode = Schema.RequiredMode.REQUIRED) int page,
    @Schema(requiredMode = Schema.RequiredMode.REQUIRED) int size,
    @Schema(requiredMode = Schema.RequiredMode.REQUIRED) long totalItems) {

  public record AdminLeaderboardCity(
      @Schema(requiredMode = Schema.RequiredMode.REQUIRED) long id,
      @Schema(requiredMode = Schema.RequiredMode.REQUIRED) String name) {}

  /**
   * @param running mùa đang chạy; {@code false} là đã kết thúc (BR-01)
   */
  public record AdminLeaderboardSeason(
      @Schema(requiredMode = Schema.RequiredMode.REQUIRED) long id,
      @Schema(requiredMode = Schema.RequiredMode.REQUIRED) String name,
      @Schema(requiredMode = Schema.RequiredMode.REQUIRED) boolean running) {}

  /** BR-08, BR-09: số thành viên và tên, theo thời điểm của mùa. */
  public record AdminLeaderboardEntry(
      @Schema(requiredMode = Schema.RequiredMode.REQUIRED) int rank,
      @Schema(requiredMode = Schema.RequiredMode.REQUIRED) long groupId,
      @Schema(requiredMode = Schema.RequiredMode.REQUIRED) String name,
      @Schema(requiredMode = Schema.RequiredMode.REQUIRED) int points,
      @Schema(requiredMode = Schema.RequiredMode.REQUIRED) List<AdminLeaderboardMember> members) {}

  public record AdminLeaderboardMember(
      String name, @Schema(requiredMode = Schema.RequiredMode.REQUIRED) boolean leader) {}
}
