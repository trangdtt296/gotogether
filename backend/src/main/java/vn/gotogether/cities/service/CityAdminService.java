package vn.gotogether.cities.service;

import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Objects;
import java.util.regex.Pattern;
import java.util.stream.Collectors;
import lombok.RequiredArgsConstructor;
import org.locationtech.jts.geom.Geometry;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import tools.jackson.core.type.TypeReference;
import tools.jackson.databind.json.JsonMapper;
import vn.gotogether.cities.domain.City;
import vn.gotogether.cities.domain.CityBoundary;
import vn.gotogether.cities.domain.CityStatus;
import vn.gotogether.cities.dto.request.CreateCityRequest;
import vn.gotogether.cities.dto.request.SaveCityBoundaryRequest;
import vn.gotogether.cities.dto.request.UpdateCityRequest;
import vn.gotogether.cities.dto.response.AdminCityDetailResponse;
import vn.gotogether.cities.dto.response.AdminCityResponse;
import vn.gotogether.cities.repository.CityRepository;
import vn.gotogether.cities.repository.CityRepository.CityCount;
import vn.gotogether.shared.audit.AdminAuditLogger;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.shared.error.NotFoundException;

/** ADM-18 Danh mục thành phố: xem, thêm, sửa, lưu vùng địa lý, xóa (khi chưa dùng). */
@Service
@RequiredArgsConstructor
@Transactional
public class CityAdminService {

  static final String ACTION_CREATE = "CITY_CREATE";
  static final String ACTION_UPDATE = "CITY_UPDATE";
  static final String ACTION_BOUNDARY = "CITY_BOUNDARY_UPDATE";
  static final String ACTION_DELETE = "CITY_DELETE";
  static final String TARGET_TYPE = "CITY";

  /** V-02: tên 2–40 ký tự. */
  static final int NAME_MIN = 2;

  static final int NAME_MAX = 40;

  /** Mã thành phố: 2–10 chữ in hoa không dấu hoặc số (10 = độ dài cột). */
  private static final Pattern CODE = Pattern.compile("[A-Z0-9]{2,10}");

  /** MSG-A18-02 khi đa giác tự cắt (không chồng thành phố cụ thể nào). */
  private static final String OTHER_CITY_FALLBACK = "thành phố khác";

  private static final String PARAM_CITY = "thành phố";
  private static final String PARAM_OTHER_CITY = "thành phố khác";

  private static final TypeReference<BoundaryJson> BOUNDARY_TYPE = new TypeReference<>() {};

  private final CityRepository cities;
  private final AdminAuditLogger audit;
  private final JsonMapper json;

  /** Người thao tác, ghi vào nhật ký quản trị (ADM-25). */
  public record Actor(String accountId, String role, String ipAddress) {}

  /** Bảng thành phố (luồng chính bước 1). Danh mục nhỏ (vài chục dòng) nên không phân trang. */
  @Transactional(readOnly = true)
  public List<AdminCityResponse> list() {
    Map<Long, Long> missions = toMap(cities.countMissions());
    Map<Long, Long> groups = toMap(cities.countActiveGroups());
    return cities.findByDeletedFalseOrderBySortOrderAscIdAsc().stream()
        .map(
            c ->
                new AdminCityResponse(
                    c.getId(),
                    c.getCode(),
                    c.getName(),
                    c.getShortName(),
                    c.getSortOrder(),
                    c.getStatus(),
                    missions.getOrDefault(c.getId(), 0L),
                    groups.getOrDefault(c.getId(), 0L),
                    c.getBoundaryGeojson() != null,
                    // BR-02, AT-01: đã dùng thì không có nút Xóa
                    !cities.isInUse(c.getId())))
        .toList();
  }

  @Transactional(readOnly = true)
  public AdminCityDetailResponse detail(long id) {
    return toDetail(find(id));
  }

  /** A1: thêm thành phố, luôn ở trạng thái Tạm ẩn tới khi có vùng và đủ nhiệm vụ. */
  public AdminCityDetailResponse create(CreateCityRequest body, Actor actor) {
    String code = body.code().trim().toUpperCase(Locale.ROOT);
    if (!CODE.matcher(code).matches() || cities.existsByCodeIgnoreCase(code)) {
      throw new BusinessException(MsgCode.MSG_A18_05, HttpStatus.UNPROCESSABLE_CONTENT);
    }
    String name = checkName(body.name(), null);
    City city = new City();
    city.setCode(code);
    city.setName(name);
    city.setShortName(body.shortName().trim());
    city.setSortOrder(body.sortOrder());
    city.setStatus(CityStatus.HIDDEN);
    cities.saveAndFlush(city);
    log(actor, ACTION_CREATE, city, code + " – " + name);
    return toDetail(city);
  }

  /** Sửa tên, tên ngắn, thứ tự, trạng thái. */
  public AdminCityDetailResponse update(long id, UpdateCityRequest body, Actor actor) {
    City city = find(id);
    String name = checkName(body.name(), id);
    if (body.status() == CityStatus.ACTIVE && city.getBoundaryGeojson() == null) {
      // Thành phố chưa có vùng thì app không xác định được "Bạn đang ở" (APP-08 BR-03)
      throw new BusinessException(MsgCode.MSG_A18_06, HttpStatus.UNPROCESSABLE_CONTENT);
    }
    String changes = describeChanges(city, name, body);
    city.setName(name);
    city.setShortName(body.shortName().trim());
    city.setSortOrder(body.sortOrder());
    city.setStatus(body.status());
    cities.saveAndFlush(city);
    if (!changes.isEmpty()) {
      log(actor, ACTION_UPDATE, city, changes);
    }
    return toDetail(city);
  }

  /**
   * AC-01: lưu vùng. V-01 / BR-01: đa giác hợp lệ và không chồng vùng thành phố khác (kể cả thành
   * phố Tạm ẩn). BR-03: vùng mới áp dụng cho lượt check-in sau thời điểm lưu (lượt cũ đã lưu kết
   * quả, không tính lại); ghi nhật ký quản trị.
   */
  public AdminCityDetailResponse saveBoundary(long id, SaveCityBoundaryRequest body, Actor actor) {
    List<City> all = cities.lockAllActiveRows();
    City city =
        all.stream()
            .filter(c -> c.getId() == id)
            .findFirst()
            .orElseThrow(() -> new NotFoundException("Không có thành phố " + id));
    Geometry geometry = CityBoundary.toGeometry(body.coordinates());
    if (!CityBoundary.isValid(geometry)) {
      throw invalidBoundary(OTHER_CITY_FALLBACK);
    }
    for (City other : all) {
      if (other.getId() == id || other.getBoundaryGeojson() == null) {
        continue;
      }
      Geometry otherGeometry = CityBoundary.toGeometry(readBoundary(other));
      if (otherGeometry != null && CityBoundary.overlaps(geometry, otherGeometry)) {
        throw invalidBoundary(other.getName());
      }
    }
    List<List<List<List<Double>>>> coordinates = CityBoundary.normalize(body.coordinates());
    city.setBoundaryGeojson(json.writeValueAsString(new BoundaryJson(coordinates)));
    cities.saveAndFlush(city);
    log(
        actor,
        ACTION_BOUNDARY,
        city,
        city.getName() + ": " + CityBoundary.pointCount(coordinates) + " điểm");
    return toDetail(city);
  }

  /** BR-02: chỉ xóa (mềm) thành phố chưa có nhóm, nhiệm vụ, người chơi; còn lại chỉ Tạm ẩn. */
  public void delete(long id, Actor actor) {
    City city = find(id);
    if (cities.isInUse(id)) {
      throw new BusinessException(MsgCode.MSG_A18_08, HttpStatus.CONFLICT)
          .param(PARAM_CITY, city.getName());
    }
    city.setDeleted(true);
    cities.saveAndFlush(city);
    log(actor, ACTION_DELETE, city, city.getCode() + " – " + city.getName());
  }

  /** V-02: tên 2–40 ký tự, không trùng thành phố khác. */
  private String checkName(String raw, Long excludeId) {
    String name = raw.trim().replaceAll("\\s+", " ");
    if (name.length() < NAME_MIN
        || name.length() > NAME_MAX
        || cities.existsName(name, excludeId)) {
      throw new BusinessException(MsgCode.MSG_A18_04, HttpStatus.UNPROCESSABLE_CONTENT);
    }
    return name;
  }

  private static BusinessException invalidBoundary(String otherCity) {
    return new BusinessException(MsgCode.MSG_A18_02, HttpStatus.UNPROCESSABLE_CONTENT)
        .param(PARAM_OTHER_CITY, otherCity);
  }

  private City find(long id) {
    return cities
        .findByIdAndDeletedFalse(id)
        .orElseThrow(() -> new NotFoundException("Không có thành phố " + id));
  }

  private List<List<List<List<Double>>>> readBoundary(City city) {
    String raw = city.getBoundaryGeojson();
    return raw == null ? null : json.readValue(raw, BOUNDARY_TYPE).coordinates();
  }

  private AdminCityDetailResponse toDetail(City c) {
    List<List<List<List<Double>>>> boundary = readBoundary(c);
    return new AdminCityDetailResponse(
        c.getId(),
        c.getCode(),
        c.getName(),
        c.getShortName(),
        c.getSortOrder(),
        c.getStatus(),
        boundary,
        CityBoundary.pointCount(boundary),
        c.getUpdatedAt() != null ? c.getUpdatedAt() : c.getCreatedAt());
  }

  private static String describeChanges(City city, String name, UpdateCityRequest body) {
    StringBuilder sb = new StringBuilder();
    appendChange(sb, "tên", city.getName(), name);
    appendChange(sb, "tên ngắn", city.getShortName(), body.shortName().trim());
    appendChange(sb, "thứ tự", city.getSortOrder(), body.sortOrder());
    appendChange(sb, "trạng thái", city.getStatus(), body.status());
    return sb.toString();
  }

  private static void appendChange(StringBuilder sb, String field, Object from, Object to) {
    if (!Objects.equals(from, to)) {
      sb.append(sb.isEmpty() ? "" : "; ").append(field).append(": ").append(from).append(" → ");
      sb.append(to);
    }
  }

  private void log(Actor actor, String action, City city, String reason) {
    audit.log(
        actor.accountId(),
        actor.role(),
        actor.ipAddress(),
        action,
        TARGET_TYPE,
        String.valueOf(city.getId()),
        reason);
  }

  private static Map<Long, Long> toMap(List<CityCount> counts) {
    return counts.stream().collect(Collectors.toMap(CityCount::getCityId, CityCount::getTotal));
  }

  /** Dạng lưu ở cột {@code boundary_geojson}: GeoJSON geometry MultiPolygon. */
  record BoundaryJson(String type, List<List<List<List<Double>>>> coordinates) {
    BoundaryJson(List<List<List<List<Double>>>> coordinates) {
      this("MultiPolygon", coordinates);
    }
  }
}
