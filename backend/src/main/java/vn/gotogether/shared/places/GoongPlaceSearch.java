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
 * Goong (prod): gợi ý bằng Place/AutoComplete, lấy tọa độ khi chọn bằng Place/Detail. Khóa API
 * {@code GOONG_API_KEY} chỉ nằm ở backend, không đưa xuống trình duyệt.
 */
@Component
@ConditionalOnProperty(name = "app.places.provider", havingValue = "goong")
class GoongPlaceSearch implements PlaceSearch {

  private static final String DEFAULT_BASE = "https://rsapi.goong.io";

  private final RestClient http;
  private final String baseUrl;
  private final String apiKey;

  GoongPlaceSearch(PlaceSearchProperties props) {
    if (props.goongApiKey() == null || props.goongApiKey().isBlank()) {
      throw new IllegalStateException("Thiếu GOONG_API_KEY khi app.places.provider=goong");
    }
    SimpleClientHttpRequestFactory factory = new SimpleClientHttpRequestFactory();
    factory.setConnectTimeout(Duration.ofSeconds(3));
    factory.setReadTimeout(Duration.ofSeconds(5));
    this.http = RestClient.builder().requestFactory(factory).build();
    this.apiKey = props.goongApiKey();
    this.baseUrl =
        props.goongBaseUrl() == null || props.goongBaseUrl().isBlank()
            ? DEFAULT_BASE
            : props.goongBaseUrl();
  }

  @Override
  public List<Place> search(String query, Bias bias) {
    UriComponentsBuilder uri =
        UriComponentsBuilder.fromUriString(baseUrl + "/Place/AutoComplete")
            .queryParam("api_key", apiKey)
            .queryParam("input", query)
            .queryParam("limit", 6);
    if (bias != null) {
      uri.queryParam("location", bias.centerLat() + "," + bias.centerLng());
    }
    try {
      JsonNode root = http.get().uri(uri.build().encode().toUri()).retrieve().body(JsonNode.class);
      List<Place> places = new ArrayList<>();
      JsonNode predictions = root == null ? null : root.path("predictions");
      if (predictions != null && predictions.isArray()) {
        for (JsonNode n : predictions) {
          JsonNode fmt = n.path("structured_formatting");
          String main = fmt.path("main_text").asString("");
          String description = n.path("description").asString("");
          places.add(
              new Place(
                  n.path("place_id").asString(""),
                  main.isBlank() ? description : main,
                  description,
                  null,
                  null));
        }
      }
      return places;
    } catch (RuntimeException e) {
      throw new PlaceSearchException("Goong lỗi", e);
    }
  }

  @Override
  public Optional<Place> detail(String placeId) {
    if (placeId == null || !placeId.matches("[A-Za-z0-9_\\-=+/.]{1,300}")) {
      return Optional.empty();
    }
    UriComponentsBuilder uri =
        UriComponentsBuilder.fromUriString(baseUrl + "/Place/Detail")
            .queryParam("api_key", apiKey)
            .queryParam("place_id", placeId);
    try {
      JsonNode result =
          http.get().uri(uri.build().encode().toUri()).retrieve().body(JsonNode.class);
      JsonNode r = result == null ? null : result.path("result");
      if (r == null || r.isMissingNode() || r.path("geometry").isMissingNode()) {
        return Optional.empty();
      }
      JsonNode loc = r.path("geometry").path("location");
      return Optional.of(
          new Place(
              placeId,
              r.path("name").asString(""),
              r.path("formatted_address").asString(""),
              loc.path("lat").asDouble(),
              loc.path("lng").asDouble()));
    } catch (RuntimeException e) {
      throw new PlaceSearchException("Goong lỗi", e);
    }
  }

  @Override
  public Optional<Place> reverse(double latitude, double longitude) {
    UriComponentsBuilder uri =
        UriComponentsBuilder.fromUriString(baseUrl + "/Geocode")
            .queryParam("api_key", apiKey)
            .queryParam("latlng", latitude + "," + longitude);
    try {
      JsonNode root = http.get().uri(uri.build().encode().toUri()).retrieve().body(JsonNode.class);
      JsonNode first = root == null ? null : root.path("results").path(0);
      if (first == null || first.isMissingNode()) {
        return Optional.empty();
      }
      String address = first.path("formatted_address").asString("");
      String name = first.path("name").asString("");
      return Optional.of(
          new Place(
              first.path("place_id").asString(""),
              name.isBlank() ? address : name,
              address,
              latitude,
              longitude));
    } catch (RuntimeException e) {
      throw new PlaceSearchException("Goong lỗi", e);
    }
  }
}
