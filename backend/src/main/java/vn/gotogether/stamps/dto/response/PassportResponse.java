package vn.gotogether.stamps.dto.response;

import java.time.Instant;
import java.util.List;
import vn.gotogether.missions.api.StampIcon;

/**
 * Hộ chiếu của một thành phố trong một mùa (APP-22).
 *
 * @param seasonId {@code null} khi thành phố chưa có mùa nào để hiện
 * @param currentWeekNo tuần đang diễn ra của mùa đang chọn; {@code null} khi mùa không chạy
 * @param weeks mới nhất đứng đầu (luồng chính bước 3)
 * @param hasGroup người dùng đang có ít nhất 1 nhóm (A4)
 */
public record PassportResponse(
    String displayName,
    long cityId,
    List<PassportOption> cities,
    Long seasonId,
    List<PassportOption> seasons,
    int weekCount,
    Integer currentWeekNo,
    int stampCount,
    int posterMinStamps,
    boolean hasGroup,
    List<PassportWeek> weeks) {

  public record PassportOption(long id, String name) {}

  /** BR-03: tuần đã qua, tuần này, tuần chưa tới. */
  public enum WeekStatus {
    PAST,
    CURRENT,
    FUTURE
  }

  public record PassportWeek(int weekNo, WeekStatus status, List<PassportSlot> slots) {}

  /**
   * @param difficulty EASY, MEDIUM, HARD
   * @param missionId nhiệm vụ mở APP-09 khi ô tuần này còn trống và đang có nhóm (AC-04)
   */
  public record PassportSlot(String difficulty, Long missionId, PassportStamp stamp) {}

  /** {@code icon}: hình của nhiệm vụ (ADM-04 BR-09); rỗng thì dùng hình theo độ khó. */
  public record PassportStamp(
      long missionId, String missionTitle, Instant awardedAt, StampIcon icon) {}
}
