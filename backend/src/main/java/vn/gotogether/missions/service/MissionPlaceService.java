package vn.gotogether.missions.service;

import java.time.Clock;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.concurrent.ConcurrentHashMap;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.ObjectProvider;
import org.springframework.stereotype.Service;
import vn.gotogether.cities.api.CityApi;
import vn.gotogether.missions.dto.response.PlaceSearchResponse;
import vn.gotogether.missions.dto.response.PlaceSearchResponse.PlaceResponse;
import vn.gotogether.shared.places.PlaceSearch;
import vn.gotogether.shared.places.PlaceSearch.Bias;
import vn.gotogether.shared.places.PlaceSearch.Place;
import vn.gotogether.shared.places.PlaceSearch.PlaceSearchException;

/** ADM-04: tìm địa điểm theo tên để đặt tọa độ nhiệm vụ. */
@Slf4j
@Service
public class MissionPlaceService {

  static final int QUERY_MIN = 3;
  static final int QUERY_MAX = 100;

  /** Mỗi tài khoản admin tối đa số lượt tìm trong 1 phút, tránh dùng hết hạn mức chung. */
  static final int LIMIT_PER_MINUTE = 30;

  private final PlaceSearch provider; // null = chưa cấu hình
  private final CityApi cities;
  private final Clock clock;
  private final Map<String, long[]> windows = new ConcurrentHashMap<>();

  MissionPlaceService(ObjectProvider<PlaceSearch> provider, CityApi cities, Clock clock) {
    this.provider = provider.getIfAvailable();
    this.cities = cities;
    this.clock = clock;
  }

  public PlaceSearchResponse search(String query, Long cityId, String accountId) {
    String q = query == null ? "" : query.strip();
    if (provider == null || q.length() < QUERY_MIN || q.length() > QUERY_MAX) {
      return new PlaceSearchResponse(provider != null, List.of());
    }
    if (!allow(accountId)) {
      return new PlaceSearchResponse(false, List.of());
    }
    Bias bias =
        cityId == null
            ? null
            : cities
                .bounds(cityId)
                .map(b -> new Bias(b.minLat(), b.minLng(), b.maxLat(), b.maxLng()))
                .orElse(null);
    try {
      return new PlaceSearchResponse(
          true, provider.search(q, bias).stream().map(MissionPlaceService::toResponse).toList());
    } catch (PlaceSearchException e) {
      log.warn("Tìm địa điểm lỗi: {}", e.getMessage());
      return new PlaceSearchResponse(false, List.of());
    }
  }

  /** Tọa độ của một gợi ý chưa có tọa độ. */
  public Optional<PlaceResponse> detail(String placeId) {
    if (provider == null) {
      return Optional.empty();
    }
    try {
      return provider.detail(placeId).map(MissionPlaceService::toResponse);
    } catch (PlaceSearchException e) {
      log.warn("Lấy chi tiết địa điểm lỗi: {}", e.getMessage());
      return Optional.empty();
    }
  }

  private boolean allow(String accountId) {
    long now = clock.millis();
    long[] w =
        windows.compute(
            accountId,
            (k, cur) ->
                cur == null || now - cur[0] >= 60_000
                    ? new long[] {now, 1}
                    : new long[] {cur[0], cur[1] + 1});
    return w[1] <= LIMIT_PER_MINUTE;
  }

  private static PlaceResponse toResponse(Place p) {
    return new PlaceResponse(
        p.id(), p.name(), p.address(), p.latitude(), p.longitude(), p.approximate());
  }
}
