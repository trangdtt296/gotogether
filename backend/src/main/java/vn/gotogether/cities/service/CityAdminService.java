package vn.gotogether.cities.service;

import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Objects;
import java.util.regex.Pattern;
import java.util.stream.Collectors;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.cities.domain.City;
import vn.gotogether.cities.domain.CityStatus;
import vn.gotogether.cities.dto.request.CreateCityRequest;
import vn.gotogether.cities.dto.request.UpdateCityRequest;
import vn.gotogether.cities.dto.response.AdminCityDetailResponse;
import vn.gotogether.cities.dto.response.AdminCityResponse;
import vn.gotogether.cities.dto.response.ProvinceResponse;
import vn.gotogether.cities.repository.CityRepository;
import vn.gotogether.cities.repository.CityRepository.CityCount;
import vn.gotogether.shared.audit.AdminAuditLogger;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.shared.error.NotFoundException;

/** ADM-18 Danh mục thành phố: xem, thêm, sửa, chọn tỉnh / thành, xóa (khi chưa dùng). */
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

  /** MSG-A18-02 khi mã tỉnh không có trong danh mục. */
  private static final String OTHER_CITY_FALLBACK = "thành phố khác";

  private static final String PARAM_CITY = "thành phố";
  private static final String PARAM_OTHER_CITY = "thành phố khác";

  private final CityRepository cities;
  private final AdminAuditLogger audit;
  private final ProvinceCatalog provinces;

  /** Người thao tác, ghi vào nhật ký quản trị (ADM-25). */
  public record Actor(String accountId, String role, String ipAddress) {}

  /** Bảng thành phố (luồng chính bước 1). Danh mục nhỏ (tối đa 34 dòng) nên không phân trang. */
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
                    c.getProvinceCode(),
                    provinceName(c.getProvinceCode()),
                    missions.getOrDefault(c.getId(), 0L),
                    groups.getOrDefault(c.getId(), 0L),
                    // BR-02, AT-01: đã dùng thì không có nút Xóa
                    !cities.isInUse(c.getId())))
        .toList();
  }

  /** Danh sách tỉnh / thành để chọn, kèm thành phố đang giữ tỉnh đó. */
  @Transactional(readOnly = true)
  public List<ProvinceResponse> listProvinces() {
    Map<String, Long> taken =
        cities.findByDeletedFalseOrderBySortOrderAscIdAsc().stream()
            .filter(c -> c.getProvinceCode() != null)
            .collect(Collectors.toMap(City::getProvinceCode, City::getId));
    return provinces.all().stream()
        .map(p -> new ProvinceResponse(p.code(), p.name(), p.shortName(), taken.get(p.code())))
        .toList();
  }

  @Transactional(readOnly = true)
  public AdminCityDetailResponse detail(long id) {
    return toDetail(find(id));
  }

  /** A1: thêm thành phố, luôn ở trạng thái Tạm ẩn tới khi đủ nhiệm vụ. */
  public AdminCityDetailResponse create(CreateCityRequest body, Actor actor) {
    String code = body.code().trim().toUpperCase(Locale.ROOT);
    if (!CODE.matcher(code).matches() || cities.existsByCodeIgnoreCase(code)) {
      throw new BusinessException(MsgCode.MSG_A18_05, HttpStatus.UNPROCESSABLE_CONTENT);
    }
    String name = checkName(body.name(), null);
    checkProvince(body.provinceCode(), null);
    City city = new City();
    city.setCode(code);
    city.setName(name);
    city.setShortName(body.shortName().trim());
    city.setSortOrder(body.sortOrder());
    city.setStatus(CityStatus.HIDDEN);
    city.setProvinceCode(body.provinceCode());
    cities.saveAndFlush(city);
    log(
        actor,
        ACTION_CREATE,
        city,
        code + " – " + name + " – " + provinceName(body.provinceCode()));
    return toDetail(city);
  }

  /**
   * Sửa tên, tên ngắn, thứ tự, trạng thái, tỉnh / thành. BR-03: đổi tỉnh (đổi vùng) áp dụng cho
   * lượt check-in sau thời điểm lưu, ghi nhật ký riêng.
   */
  public AdminCityDetailResponse update(long id, UpdateCityRequest body, Actor actor) {
    City city = find(id);
    String name = checkName(body.name(), id);
    checkProvince(body.provinceCode(), id);
    String changes = describeChanges(city, name, body);
    String previousProvince = city.getProvinceCode();
    city.setName(name);
    city.setShortName(body.shortName().trim());
    city.setSortOrder(body.sortOrder());
    city.setStatus(body.status());
    city.setProvinceCode(body.provinceCode());
    cities.saveAndFlush(city);
    if (!changes.isEmpty()) {
      log(actor, ACTION_UPDATE, city, changes);
    }
    if (!Objects.equals(previousProvince, body.provinceCode())) {
      log(actor, ACTION_BOUNDARY, city, city.getName() + ": " + provinceName(body.provinceCode()));
    }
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

  /** V-01, BR-01: tỉnh có trong danh mục và chưa thuộc thành phố khác (MSG-A18-02). */
  private void checkProvince(String provinceCode, Long cityId) {
    if (provinces.find(provinceCode).isEmpty()) {
      throw invalidProvince(OTHER_CITY_FALLBACK);
    }
    cities
        .findFirstByProvinceCodeAndDeletedFalse(provinceCode)
        .filter(other -> !other.getId().equals(cityId))
        .ifPresent(
            other -> {
              throw invalidProvince(other.getName());
            });
  }

  private static BusinessException invalidProvince(String otherCity) {
    return new BusinessException(MsgCode.MSG_A18_02, HttpStatus.UNPROCESSABLE_CONTENT)
        .param(PARAM_OTHER_CITY, otherCity);
  }

  private String provinceName(String code) {
    return provinces.find(code).map(ProvinceCatalog.Province::name).orElse(null);
  }

  private City find(long id) {
    return cities
        .findByIdAndDeletedFalse(id)
        .orElseThrow(() -> new NotFoundException("Không có thành phố " + id));
  }

  private AdminCityDetailResponse toDetail(City c) {
    return new AdminCityDetailResponse(
        c.getId(),
        c.getCode(),
        c.getName(),
        c.getShortName(),
        c.getSortOrder(),
        c.getStatus(),
        c.getProvinceCode(),
        provinceName(c.getProvinceCode()),
        provinces.find(c.getProvinceCode()).map(ProvinceCatalog.Province::coordinates).orElse(null),
        c.getUpdatedAt() != null ? c.getUpdatedAt() : c.getCreatedAt());
  }

  private static String describeChanges(City city, String name, UpdateCityRequest body) {
    StringBuilder sb = new StringBuilder();
    appendChange(sb, "tên", city.getName(), name);
    appendChange(sb, "tên ngắn", city.getShortName(), body.shortName().trim());
    appendChange(sb, "thứ tự", city.getSortOrder(), body.sortOrder());
    appendChange(sb, "trạng thái", city.getStatus(), body.status());
    appendChange(sb, "tỉnh", city.getProvinceCode(), body.provinceCode());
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
}
