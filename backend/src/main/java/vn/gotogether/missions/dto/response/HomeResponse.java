package vn.gotogether.missions.dto.response;

import io.swagger.v3.oas.annotations.media.Schema;
import java.time.Instant;
import java.util.List;

/**
 * Dữ liệu Trang chủ (APP-07 mục 11).
 *
 * @param nearbyCity thành phố đang đứng khi khác thành phố đang xem (A4, MSG-07-03)
 * @param pendingApproval chưa có nhóm ở thành phố này nhưng đang chờ duyệt (GT-038)
 * @param weekEndsAt hạn chót tuần theo mùa (QĐ-75); {@code null} khi đang ngoài mùa
 * @param nextWeekStartsAt giờ bắt đầu tuần chơi kế tiếp để app tự đặt nhắc (APP-39 BR-03, QĐ-82);
 *     {@code null} khi mùa đã công bố không còn tuần nào sau
 * @param serverTime giờ máy chủ, để app đếm ngược không theo giờ máy (mục 12)
 */
public record HomeResponse(
    String displayName,
    HomeCity city,
    @Schema(nullable = true) HomeCity nearbyCity,
    List<HomeGroup> groups,
    @Schema(nullable = true) Long selectedGroupId,
    boolean pendingApproval,
    int maxMembers,
    List<HomeMission> missions,
    MissionAreaStatus missionAreaStatus,
    int weekPoints,
    @Schema(nullable = true) Instant weekEndsAt,
    @Schema(nullable = true) Instant nextWeekStartsAt,
    Instant serverTime,
    int unreadNotifications,
    HomeMissionPoints missionPoints) {

  /**
   * V-01: đủ 3 nhiệm vụ / đang giao tuần (MSG-07-02) / chưa xếp đủ (MSG-07-05) / thành phố chưa mở
   * mùa (MSG-07-06).
   */
  public enum MissionAreaStatus {
    READY,
    WEEK_ROLLOVER,
    INCOMPLETE,
    NO_SEASON
  }

  public record HomeCity(long id, String name) {}

  /** Điểm từng mức từ tham số (ADM-22), để ô chưa có nhiệm vụ vẫn ghi điểm. */
  public record HomeMissionPoints(int easy, int medium, int hard) {}

  public record HomeGroup(
      long id,
      String name,
      @Schema(nullable = true) String avatarUrl,
      HomeCity city,
      int memberCount) {}

  /**
   * Thẻ nhiệm vụ (BR-06).
   *
   * @param difficulty EASY / MEDIUM / HARD
   * @param cityFree nhiệm vụ tự do trong thành phố: {@code place} là khu vực
   * @param completed nhóm đang chọn đã hoàn thành
   */
  public record HomeMission(
      long id,
      String difficulty,
      int points,
      String title,
      boolean cityFree,
      String place,
      boolean completed) {}
}
