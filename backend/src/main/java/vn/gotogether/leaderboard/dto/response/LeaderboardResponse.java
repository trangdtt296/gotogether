package vn.gotogether.leaderboard.dto.response;

import java.util.List;

/**
 * Bảng xếp hạng một thành phố trong một mùa (APP-27). Chỉ có tên nhóm, không tên thành viên
 * (BR-06).
 *
 * @param seasonId {@code null} khi thành phố chưa có mùa nào bắt đầu
 * @param settling mùa đã kết thúc, đang chốt kết quả (BR-09, MSG-27-02)
 * @param entries top 100 (BR-05)
 * @param mine nhóm của người xem ở thành phố này; {@code rank} null là chưa có điểm
 */
public record LeaderboardResponse(
    long cityId,
    List<LeaderboardOption> cities,
    Long seasonId,
    List<LeaderboardOption> seasons,
    boolean settling,
    List<LeaderboardEntry> entries,
    LeaderboardEntry mine) {

  public record LeaderboardOption(long id, String name) {}

  public record LeaderboardEntry(
      Integer rank, long groupId, String name, String avatarUrl, int points) {}
}
