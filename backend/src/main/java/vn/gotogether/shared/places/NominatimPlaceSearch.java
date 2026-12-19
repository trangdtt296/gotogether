package vn.gotogether.shared.places;

import java.time.Duration;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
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

  private static final Pattern HOUSE_PREFIX =
      Pattern.compile("^(?:số|so|no\\.?)\\s+(?=\\d)", Pattern.CASE_INSENSITIVE);
  private static final Pattern HOUSE_NUMBER = Pattern.compile("^\\d+[\\w/-]*\\s+(.+)$");

  @Override
  public List<Place> search(String query, Bias bias) {
    // "số 12 Hàng Bè" → "12 Hàng Bè" (Nominatim không hiểu chữ "số")
    String q = HOUSE_PREFIX.matcher(query.trim()).replaceFirst("");
    List<Place> places = searchOnce(q, bias);
    if (places.isEmpty()) {
      // OSM chưa có nhiều số nhà ở Việt Nam: không thấy số nhà thì tìm lại theo tên đường
      Matcher m = HOUSE_NUMBER.matcher(q);
      if (m.matches()) {
        places = searchOnce(m.group(1), bias);
      }
    }
    return places;
  }

  private List<Place> searchOnce(String query, Bias bias) {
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
                  Double.parseDouble(n.path("lon").asString("0")),
                  !isPrecise(n.path("category").asString(""), n.path("type").asString(""))));
        }
      }
      return places;
    } catch (RuntimeException e) {
      throw new PlaceSearchException("Nominatim lỗi", e);
    }
  }

  /** Nhà, quán, cửa hàng… có tọa độ đúng cửa; đường, khu vực, hồ… chỉ là gần đúng. */
  private static boolean isPrecise(String category, String type) {
    return "house".equals(type)
        || switch (category) {
          case "building",
              "amenity",
              "shop",
              "tourism",
              "leisure",
              "office",
              "craft",
              "historic",
              "healthcare" ->
              true;
          default -> false;
        };
  }

  @Override
  public Optional<Place> detail(String placeId) {
    return Optional.empty(); // kết quả đã có tọa độ
  }

  @Override
  public Optional<Place> reverse(double latitude, double longitude) {
    UriComponentsBuilder uri =
        UriComponentsBuilder.fromUriString(baseUrl + "/reverse")
            .queryParam("lat", latitude)
            .queryParam("lon", longitude)
            .queryParam("format", "jsonv2")
            .queryParam("accept-language", "vi");
    try {
      JsonNode n = http.get().uri(uri.build().encode().toUri()).retrieve().body(JsonNode.class);
      String display = n == null ? "" : n.path("display_name").asString("");
      if (display.isBlank()) {
        return Optional.empty();
      }
      String name = n.path("name").asString("");
      if (name.isBlank()) {
        name = display.contains(",") ? display.substring(0, display.indexOf(',')) : display;
      }
      return Optional.of(
          new Place(n.path("place_id").asString(""), name, display, latitude, longitude));
    } catch (RuntimeException e) {
      throw new PlaceSearchException("Nominatim lỗi", e);
    }
  }
}
