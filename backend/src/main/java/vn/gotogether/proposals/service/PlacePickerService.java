package vn.gotogether.proposals.service;

import java.time.Clock;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.concurrent.ConcurrentHashMap;
import java.util.function.Supplier;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.ObjectProvider;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import vn.gotogether.cities.api.CityApi;
import vn.gotogether.cities.api.CityApi.CitySummary;
import vn.gotogether.proposals.dto.response.AppPin;
import vn.gotogether.proposals.dto.response.AppPlaceArea;
import vn.gotogether.proposals.dto.response.AppPlaceList;
import vn.gotogether.proposals.dto.response.AppPlaceList.AppPlace;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.shared.error.NotFoundException;
import vn.gotogether.shared.places.PlaceSearch;
import vn.gotogether.shared.places.PlaceSearch.Bias;
import vn.gotogether.shared.places.PlaceSearch.Place;
import vn.gotogether.shared.places.PlaceSearch.PlaceSearchException;

/** APP-30 Chọn địa điểm cho đề xuất. */
@Slf4j
@Service
public class PlacePickerService {

  static final int QUERY_MIN = 3;
  static final int QUERY_MAX = 100;

  /** Mỗi người tối đa số lượt gọi dịch vụ bản đồ trong 1 phút, tránh dùng hết hạn mức chung. */
  static final int LIMIT_PER_MINUTE = 60;

  private final PlaceSearch provider; // null = chưa cấu hình
  private final CityApi cities;
  private final Clock clock;
  private final Map<Long, long[]> windows = new ConcurrentHashMap<>();

  /** Trung tâm đô thị không đổi nên chỉ hỏi dịch vụ bản đồ một lần cho mỗi thành phố. */
  private final Map<Long, Place> centers = new ConcurrentHashMap<>();

  PlacePickerService(ObjectProvider<PlaceSearch> provider, CityApi cities, Clock clock) {
    this.provider = provider.getIfAvailable();
    this.cities = cities;
    this.clock = clock;
  }

  public AppPlaceArea area(long cityId) {
    CitySummary city = city(cityId);
    var bounds = cities.bounds(cityId).orElse(null);
    Place center = center(city).orElse(null);
    return new AppPlaceArea(
        city.id(),
        city.name(),
        bounds == null ? null : bounds.minLat(),
        bounds == null ? null : bounds.minLng(),
        bounds == null ? null : bounds.maxLat(),
        bounds == null ? null : bounds.maxLng(),
        center == null ? null : center.latitude(),
        center == null ? null : center.longitude());
  }

  /**
   * Trung tâm thành phố = điểm dịch vụ bản đồ trả cho tên thành phố (giữa vùng tỉnh thường rơi vào
   * ngoại thành). Lỗi thì bỏ qua để app dùng giữa vùng, lần sau hỏi lại.
   */
  private Optional<Place> center(CitySummary city) {
    Place cached = centers.get(city.id());
    if (cached != null || provider == null) {
      return Optional.ofNullable(cached);
    }
    try {
      Optional<Place> found =
          provider.search(city.name(), bias(city.id())).stream()
              .findFirst()
              .flatMap(p -> p.latitude() == null ? provider.detail(p.id()) : Optional.of(p))
              .filter(p -> cities.containsPoint(city.id(), p.latitude(), p.longitude()));
      found.ifPresent(p -> centers.put(city.id(), p));
      return found;
    } catch (PlaceSearchException e) {
      log.warn("Không lấy được trung tâm thành phố: {}", e.getMessage());
      return Optional.empty();
    }
  }

  private Bias bias(long cityId) {
    return cities
        .bounds(cityId)
        .map(b -> new Bias(b.minLat(), b.minLng(), b.maxLat(), b.maxLng()))
        .orElse(null);
  }

  /** BR-02: tìm trong thành phố đã chọn. */
  public AppPlaceList search(long userId, long cityId, String query) {
    city(cityId);
    String q = query == null ? "" : query.strip();
    if (q.length() < QUERY_MIN || q.length() > QUERY_MAX) {
      return new AppPlaceList(List.of());
    }
    Bias bias = bias(cityId);
    List<Place> found = call(userId, () -> provider.search(q, bias));
    // Khung chữ nhật lấn sang tỉnh bên nên lọc lại theo ranh giới khi đã có tọa độ
    return new AppPlaceList(
        found.stream()
            .filter(
                p ->
                    p.latitude() == null
                        || cities.containsPoint(cityId, p.latitude(), p.longitude()))
            .map(PlacePickerService::toApp)
            .toList());
  }

  /** Tọa độ của một gợi ý chưa có tọa độ (AC-02). */
  public AppPlace detail(long userId, String placeId) {
    Optional<Place> place = call(userId, () -> provider.detail(placeId));
    return place
        .map(PlacePickerService::toApp)
        .orElseThrow(() -> new NotFoundException("Không tìm thấy địa điểm."));
  }

  /** BR-01, V-01: điểm ghim phải nằm trong vùng thành phố. */
  public AppPin pin(long userId, long cityId, double latitude, double longitude) {
    city(cityId);
    if (!cities.containsPoint(cityId, latitude, longitude)) {
      return new AppPin(false, null, null);
    }
    Optional<Place> place = call(userId, () -> provider.reverse(latitude, longitude));
    return new AppPin(
        true, place.map(Place::name).orElse(null), place.map(Place::address).orElse(null));
  }

  private CitySummary city(long cityId) {
    return cities
        .find(cityId)
        .orElseThrow(() -> new NotFoundException("Không tìm thấy thành phố."));
  }

  // E3: dịch vụ bản đồ lỗi hoặc quá hạn mức thì app hiện banner MSG-47-08
  private <T> T call(long userId, Supplier<T> request) {
    if (provider == null || !allow(userId)) {
      throw unavailable();
    }
    try {
      return request.get();
    } catch (PlaceSearchException e) {
      // Không ghi chữ người dùng gõ hay tọa độ vào log
      log.warn("Dịch vụ bản đồ lỗi: {}", e.getMessage());
      throw unavailable();
    }
  }

  private static BusinessException unavailable() {
    return new BusinessException(MsgCode.MSG_47_08, HttpStatus.SERVICE_UNAVAILABLE);
  }

  private boolean allow(long userId) {
    long now = clock.millis();
    long[] w =
        windows.compute(
            userId,
            (k, cur) ->
                cur == null || now - cur[0] >= 60_000
                    ? new long[] {now, 1}
                    : new long[] {cur[0], cur[1] + 1});
    return w[1] <= LIMIT_PER_MINUTE;
  }

  private static AppPlace toApp(Place p) {
    return new AppPlace(p.id(), p.name(), p.address(), p.latitude(), p.longitude());
  }
}
