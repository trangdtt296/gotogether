package vn.gotogether.leaderboard.dto.response;

import java.util.List;

/**
 * Điểm và hạng của một nhóm trong một mùa (APP-28). BR-01: không có thành viên, ảnh kép.
 *
 * @param seasonId {@code null} khi thành phố chưa có mùa nào bắt đầu
 * @param rank {@code null} là chưa có điểm
 * @param stampCount số tem (nhiệm vụ hợp lệ) nhóm đạt trong mùa
 * @param mine người xem đang là thành viên nhóm (A1)
 * @param currentWeekNo tuần đang diễn ra của mùa đang xem; {@code null} khi mùa không chạy
 * @param weeks đủ các tuần của mùa (BR-02)
 */
public record GroupRankResponse(
    long groupId,
    String name,
    String avatarUrl,
    int memberCount,
    String cityName,
    Long seasonId,
    String seasonName,
    Integer rank,
    int points,
    int stampCount,
    boolean mine,
    Integer currentWeekNo,
    List<GroupRankWeek> weeks,
    ScoringRule scoring) {

  /**
   * @param points {@code null} với tuần chưa tới (BR-02)
   */
  public record GroupRankWeek(int weekNo, Integer points) {}

  /** STT 4: điểm mỗi độ khó, lấy từ tham số hệ thống. */
  public record ScoringRule(int easy, int medium, int hard) {}
}
