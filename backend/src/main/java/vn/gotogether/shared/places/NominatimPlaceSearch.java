package vn.gotogether.shared.places;

import java.time.Duration;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.http.client.SimpleClientHttpRequestFactory;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestClient;
import org.springframework.web.util.UriComponentsBuilder;
import tools.jackson.databind.JsonNode;

/**
 * Nominatim (OpenStreetMap), dùng cho dev: không cần khóa. Máy chủ công cộng giới hạn 1 lượt / giây
 * và không dành cho tải lớn; prod dùng Goong.
 */
@Component
@ConditionalOnProperty(name = "app.places.provider", havingValue = "nominatim")
class NominatimPlaceSearch implements PlaceSearch {

  private final RestClient http;
  private final String baseUrl;

  NominatimPlaceSearch(PlaceSearchProperties props) {
    SimpleClientHttpRequestFactory factory = new SimpleClientHttpRequestFactory();
    factory.setConnectTimeout(Duration.ofSeconds(3));
    factory.setReadTimeout(Duration.ofSeconds(5));
    this.baseUrl =
        props.nominatimBaseUrl() == null || props.nominatimBaseUrl().isBlank()
            ? "https://nominatim.openstreetmap.org"
            : props.nominatimBaseUrl();
    // Chính sách Nominatim: có User-Agent nhận diện ứng dụng (không chứa thông tin cá nhân)
    this.http =
        RestClient.builder()
            .requestFactory(factory)
            .defaultHeader("User-Agent", "GoTogether-Admin/0.1")
            .build();
  }

  @Override
  public List<Place> search(String query, Bias bias) {
    UriComponentsBuilder uri =
        UriComponentsBuilder.fromUriString(baseUrl + "/search")
            .queryParam("q", query)
            .queryParam("format", "jsonv2")
            .queryParam("limit", 6)
            .queryParam("countrycodes", "vn")
            .queryParam("accept-language", "vi");
    if (bias != null) {
      uri.queryParam(
          "viewbox",
          bias.minLng() + "," + bias.maxLat() + "," + bias.maxLng() + "," + bias.minLat());
      // Chỉ trả kết quả trong khung của thành phố đang chọn (ADM-04 MSG-A04-02 vẫn kiểm tra lại khi
      // lưu)
      uri.queryParam("bounded", 1);
    }
    try {
      JsonNode root = http.get().uri(uri.build().encode().toUri()).retrieve().body(JsonNode.class);
      List<Place> places = new ArrayList<>();
      if (root != null && root.isArray()) {
        for (JsonNode n : root) {
          String display = n.path("display_name").asString("");
          String name = n.path("name").asString("");
          if (name.isBlank()) {
            name = display.contains(",") ? display.substring(0, display.indexOf(',')) : display;
          }
          places.add(
              new Place(
                  n.path("place_id").asString(""),
                  name,
                  display,
                  Double.parseDouble(n.path("lat").asString("0")),
                  Double.parseDouble(n.path("lon").asString("0"))));
        }
      }
      return places;
    } catch (RuntimeException e) {
      throw new PlaceSearchException("Nominatim lỗi", e);
    }
  }

  @Override
  public Optional<Place> detail(String placeId) {
    return Optional.empty(); // kết quả đã có tọa độ
  }
}
