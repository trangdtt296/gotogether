package vn.gotogether.stamps.api;

import java.util.Map;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.cities.api.CityApi;
import vn.gotogether.cities.api.CityApi.CitySummary;
import vn.gotogether.notifications.api.NotificationApi;
import vn.gotogether.notifications.api.NotificationApi.Category;
import vn.gotogether.notifications.api.NotificationApi.Message;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.stamps.repository.PosterRepository;

/** Poster cuối mùa cho module khác (APP-25 BR-02). */
@Service
@RequiredArgsConstructor
public class PosterApi {

  private final PosterRepository repository;
  private final NotificationApi notifications;
  private final CityApi cities;
  private final SystemParameterApi params;

  /**
   * Mùa vừa chốt: gửi MSG-25-02 "Poster mùa x ở thành phố của bạn đã sẵn sàng" cho mỗi người đủ số
   * tem tối thiểu để mở poster (BR-01).
   *
   * @return số người được báo
   */
  @Transactional
  public int notifyPosterReady(long seasonId, long cityId, String seasonName) {
    String city =
        cities.list().stream()
            .filter(c -> c.id() == cityId)
            .map(CitySummary::name)
            .findFirst()
            .orElse("");
    // Tên mùa bỏ chữ "Mùa" đầu để câu "Poster mùa {x}" không lặp
    String season = seasonName.replaceFirst("^(?i)mùa\\s+", "");
    var users =
        repository.usersWithMinStamps(
            seasonId, params.getInt(ParamKey.COMMUNITY_POSTER_MIN_STAMPS));
    for (long userId : users) {
      notifications.send(
          userId,
          Category.PROPOSAL_BADGE_VOUCHER,
          new Message("MSG-25-02", Map.of("x", season, "thành phố", city)),
          "/cities/" + cityId + "/poster?season=" + seasonId);
    }
    return users.size();
  }
}
