package vn.gotogether.stamps.dto.response;

import java.util.List;
import vn.gotogether.missions.api.StampIcon;

/**
 * Tem cá nhân của một thành phố qua mọi mùa (APP-45).
 *
 * @param stampCount tổng tem còn hiệu lực ở thành phố, mọi mùa
 * @param seasonCount số mùa đã có tem
 * @param seasonId mùa đang xem; {@code null} khi thành phố chưa có mùa nào để hiện
 * @param seasons mùa đã có tem cộng mùa đang diễn ra, mới nhất đứng đầu
 * @param weeks các tuần đã bắt đầu của mùa đang xem, mới nhất đứng đầu
 */
public record CityStampsResponse(
    long cityId,
    String cityName,
    int stampCount,
    int seasonCount,
    Long seasonId,
    List<CityStampSeason> seasons,
    List<CityStampWeek> weeks) {

  public record CityStampSeason(long id, String name) {}

  public record CityStampWeek(int weekNo, List<CityStampSlot> slots) {}

  /**
   * @param difficulty EASY, MEDIUM, HARD
   * @param missionId nhiệm vụ của con tem, mở APP-23; {@code null} khi ô còn trống
   * @param icon hình của nhiệm vụ (ADM-04 BR-09); {@code null} thì dùng hình theo độ khó
   */
  public record CityStampSlot(String difficulty, Long missionId, StampIcon icon) {}
}
