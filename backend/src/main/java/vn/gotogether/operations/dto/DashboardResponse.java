package vn.gotogether.operations.dto;

import java.time.Instant;
import java.time.LocalDate;
import java.util.List;

/**
 * Số liệu Dashboard (ADM-02). Tháng có dạng {@code yyyy-MM}, giờ Việt Nam (BR-02).
 *
 * @param cityId {@code null} là tất cả thành phố
 * @param seasonId {@code null} khi xem tất cả thành phố (mỗi thành phố có mùa riêng) hoặc thành phố
 *     chưa có mùa
 * @param months các tháng chọn được, mới nhất trước
 * @param targetPercent ngưỡng go (BR-01)
 * @param trend tối đa 4 tháng, tháng đang xem ở cuối
 * @param weeks tuần chơi của mùa; xem tất cả thành phố thì là tuần Thứ Hai – Chủ nhật
 * @param previousCompletions lượt hoàn thành của tháng trước; {@code null} khi tháng trước nằm
 *     ngoài các tháng xem được
 * @param previousNewUsers như trên, với người dùng mới
 * @param calculatedAt thời điểm tính (BR-04)
 */
public record DashboardResponse(
    Long cityId,
    List<DashboardCity> cities,
    Long seasonId,
    List<DashboardSeason> seasons,
    String month,
    List<String> months,
    int targetPercent,
    List<GoKillMonth> trend,
    List<ActiveWeek> weeks,
    Long previousWeekGroups,
    long completions,
    Long previousCompletions,
    long attemptedMissions,
    long completedMissions,
    long newUsers,
    Long previousNewUsers,
    List<AgeGroup> ages,
    Instant calculatedAt) {

  public record DashboardCity(long id, String name) {}

  public record DashboardSeason(long id, String name, boolean running) {}

  /**
   * @param ratePercent 1 chữ số thập phân; {@code null} khi chưa có nhóm hoạt động (E1)
   * @param reached đạt ngưỡng, so trên số gốc chưa làm tròn
   */
  public record GoKillMonth(
      String month, long activeGroups, long achievedGroups, Double ratePercent, boolean reached) {}

  public record ActiveWeek(LocalDate startDate, LocalDate endDate, long groups) {}

  /** Số người theo giới tính; {@code null} là có từ 1 tới 4 người, không trả số thật (BR-03). */
  public record AgeGroup(String label, Long male, Long female, Long other) {}
}
