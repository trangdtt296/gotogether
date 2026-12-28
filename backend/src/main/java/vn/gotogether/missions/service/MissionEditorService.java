package vn.gotogether.missions.service;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.Clock;
import java.time.Instant;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.cities.api.CityApi;
import vn.gotogether.cities.api.CityApi.CitySummary;
import vn.gotogether.missions.api.StampIconApi;
import vn.gotogether.missions.api.StampIconApi.StampIconOption;
import vn.gotogether.missions.dto.request.SaveMissionRequest;
import vn.gotogether.missions.dto.response.MissionDetailResponse;
import vn.gotogether.missions.dto.response.MissionEditorOptionsResponse;
import vn.gotogether.missions.repository.MissionEditorRepository;
import vn.gotogether.missions.repository.MissionEditorRepository.Row;
import vn.gotogether.missions.repository.MissionEditorRepository.Values;
import vn.gotogether.missions.service.MissionLibraryService.Actor;
import vn.gotogether.settings.api.BannedWordApi;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.shared.audit.AdminAuditLogger;
import vn.gotogether.shared.error.ApiException;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.ErrorCode;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.shared.error.NotFoundException;

/** ADM-04 Tạo / sửa nhiệm vụ. */
@Service
@RequiredArgsConstructor
@Transactional
public class MissionEditorService {

  static final String ACTION_UPDATE = "MISSION_UPDATE";

  static final int RADIUS_MIN = 30;
  static final int RADIUS_MAX = 500;

  private final MissionEditorRepository missions;
  private final CityApi cities;
  private final BannedWordApi bannedWords;
  private final SystemParameterApi params;
  private final AdminAuditLogger audit;
  private final StampIconApi stampIcons;
  private final Clock clock;

  @Transactional(readOnly = true)
  public MissionEditorOptionsResponse options() {
    return new MissionEditorOptionsResponse(
        params.getInt(ParamKey.MISSION_DEFAULT_RADIUS_M),
        RADIUS_MIN,
        RADIUS_MAX,
        params.getInt(ParamKey.MISSION_POINTS_EASY),
        params.getInt(ParamKey.MISSION_POINTS_MEDIUM),
        params.getInt(ParamKey.MISSION_POINTS_HARD),
        stampIcons.enabled());
  }

  @Transactional(readOnly = true)
  public MissionDetailResponse get(long id) {
    return toResponse(load(id));
  }

  /** AC-01, AC-02. */
  public MissionDetailResponse create(SaveMissionRequest req, Actor actor) {
    Instant now = Instant.now(clock);
    Values values = validate(req, null);
    long id = missions.insert(values, actor.accountId(), now);
    return toResponse(load(id));
  }

  /** AC-01, AC-02, A2, BR-03, BR-05. */
  public MissionDetailResponse update(long id, SaveMissionRequest req, Actor actor) {
    Instant now = Instant.now(clock);
    Row current = load(id);
    boolean locked = isLocked(current);
    Values values = validate(req, current);
    if (locked) {
      // BR-03, AT-02: chỉ tên, mô tả được đổi
      if (changesRules(current, values)) {
        // MSG-A04-07
        throw new BusinessException(MsgCode.MSG_A04_07, HttpStatus.CONFLICT);
      }
    }
    missions.update(id, values, actor.accountId(), now);
    if (locked) {
      // BR-05
      audit.log(
          actor.accountId(),
          actor.role(),
          actor.ipAddress(),
          ACTION_UPDATE,
          MissionLibraryService.TARGET_TYPE,
          String.valueOf(id),
          current.code() + " – " + changedFields(current, values));
    }
    return toResponse(load(id));
  }

  // ---------------------------------------------------------------- kiểm tra

  private Values validate(SaveMissionRequest req, Row current) {
    boolean locked = current != null && isLocked(current);
    // Đã lên lịch / phát hành vốn là Sẵn sàng: kiểm tra đầy đủ
    boolean ready = locked || "READY".equals(req.status());
    if (!locked && !"DRAFT".equals(req.status()) && !"READY".equals(req.status())) {
      throw new ApiException(ErrorCode.BAD_REQUEST, "Trạng thái lưu phải là DRAFT hoặc READY.");
    }
    List<Map<String, String>> errors = new ArrayList<>();

    // V-01 BR-04: tên, mô tả
    String title = req.title() == null ? "" : req.title().strip();
    String description = req.description() == null ? "" : req.description().strip();
    if (title.isEmpty()) {
      errors.add(error("title", "Nhập tên nhiệm vụ."));
    } else if (title.length() > 60 || (ready && title.length() < 5)) {
      errors.add(error("title", "Tên nhiệm vụ 5–60 ký tự."));
    } else if (bannedWords.containsBannedWord(title)) {
      errors.add(error("title", "Tên nhiệm vụ chứa từ không được phép."));
    }
    if (description.length() > 500 || (ready && description.length() < 20)) {
      errors.add(error("description", "Mô tả 20–500 ký tự."));
    } else if (bannedWords.containsBannedWord(description)) {
      errors.add(error("description", "Mô tả chứa từ không được phép."));
    }

    // Thành phố, loại
    CitySummary city = req.cityId() == null ? null : cities.find(req.cityId()).orElse(null);
    if (city == null) {
      errors.add(error("cityId", "Chọn thành phố."));
    }
    String type = req.type();
    if (!"SINGLE_POINT".equals(type) && !"CITY_FREE".equals(type)) {
      // BR-06: không có loại Bí mật ở MVP
      errors.add(error("type", "Chọn loại nhiệm vụ."));
    }
    String difficulty = req.difficulty();
    if (!List.of("EASY", "MEDIUM", "HARD").contains(difficulty)) {
      errors.add(error("difficulty", "Chọn độ khó."));
    }

    // V-06, BR-09: hình tem đang bật; hình đã tắt thì chỉ giữ lại được, không chọn mới
    Long iconId = req.stampIconId();
    boolean keepsIcon = current != null && Objects.equals(iconId, current.stampIconId());
    if (iconId != null
        && !keepsIcon
        && stampIcons.find(iconId).filter(StampIconOption::enabled).isEmpty()) {
      errors.add(error("stampIconId", "Hình tem này đã tắt, chọn hình khác."));
    }

    // V-02, V-03: địa điểm, bán kính
    BigDecimal lat = null;
    BigDecimal lng = null;
    Integer radius = null;
    String address = null;
    boolean single = "SINGLE_POINT".equals(type);
    if (single) {
      radius =
          req.radiusM() == null ? params.getInt(ParamKey.MISSION_DEFAULT_RADIUS_M) : req.radiusM();
      if (radius < RADIUS_MIN || radius > RADIUS_MAX) {
        errors.add(error("radiusM", "Bán kính 30–500 m."));
      }
      boolean hasPoint = req.latitude() != null && req.longitude() != null;
      if (hasPoint) {
        if (Math.abs(req.latitude()) > 90 || Math.abs(req.longitude()) > 180) {
          errors.add(error("location", "Tọa độ không hợp lệ."));
        } else {
          lat = BigDecimal.valueOf(req.latitude()).setScale(6, RoundingMode.HALF_UP);
          lng = BigDecimal.valueOf(req.longitude()).setScale(6, RoundingMode.HALF_UP);
        }
      } else if (ready) {
        errors.add(error("location", "Chọn địa điểm trên bản đồ."));
      }
      address = req.address() == null || req.address().isBlank() ? null : req.address().strip();
      if (address == null && ready && !locked) {
        // V-02: Tên địa điểm bắt buộc khi Sẵn sàng (nhiệm vụ đã khóa giữ nguyên giá trị cũ)
        errors.add(error("address", "Nhập tên địa điểm."));
      } else if (address != null && address.length() > 255) {
        errors.add(error("address", "Tên địa điểm tối đa 255 ký tự."));
      }
    }

    if (!errors.isEmpty()) {
      throw new BusinessException(MsgCode.MSG_A04_01)
          .param("Chi tiết lỗi của ô", errors.get(0).get("message"))
          .param("errors", errors);
    }
    if (lat != null && !cities.containsPoint(city.id(), lat.doubleValue(), lng.doubleValue())) {
      throw new BusinessException(MsgCode.MSG_A04_02)
          .param("thành phố", city.name())
          .param(
              "errors",
              List.of(error("location", "Địa điểm nằm ngoài vùng của " + city.name() + ".")));
    }

    String status = locked ? "READY" : req.status();
    return new Values(
        title, description, city.id(), type, lat, lng, radius, address, difficulty, iconId, status);
  }

  /** BR-03: đã lên lịch hoặc đã phát hành. */
  private static boolean isLocked(Row row) {
    return "SCHEDULED".equals(row.displayStatus()) || "PUBLISHED".equals(row.displayStatus());
  }

  private static boolean changesRules(Row cur, Values v) {
    return cur.cityId() != v.cityId()
        || !Objects.equals(cur.type(), v.type())
        || !sameDecimal(cur.latitude(), v.latitude())
        || !sameDecimal(cur.longitude(), v.longitude())
        || !Objects.equals(cur.radiusM(), v.radiusM())
        || !Objects.equals(cur.address(), v.address())
        || !Objects.equals(cur.difficulty(), v.difficulty())
        || !Objects.equals(cur.stampIconId(), v.stampIconId());
  }

  private static boolean sameDecimal(BigDecimal a, BigDecimal b) {
    return a == null ? b == null : b != null && a.compareTo(b) == 0;
  }

  private static String changedFields(Row cur, Values v) {
    List<String> fields = new ArrayList<>();
    if (!Objects.equals(cur.title(), v.title())) fields.add("tên");
    if (!Objects.equals(cur.description(), v.description())) fields.add("mô tả");
    return fields.isEmpty() ? "không đổi nội dung" : "sửa " + String.join(", ", fields);
  }

  private Row load(long id) {
    return missions
        .find(id, Instant.now(clock))
        .orElseThrow(() -> new NotFoundException("Không có nhiệm vụ " + id));
  }

  private MissionDetailResponse toResponse(Row r) {
    return new MissionDetailResponse(
        r.id(),
        r.code(),
        r.title(),
        r.description(),
        r.cityId(),
        r.cityName(),
        r.type(),
        r.latitude() == null ? null : r.latitude().doubleValue(),
        r.longitude() == null ? null : r.longitude().doubleValue(),
        r.radiusM(),
        r.address(),
        r.difficulty(),
        r.stampIconId() == null ? null : stampIcons.find(r.stampIconId()).orElse(null),
        r.source(),
        r.proposerName(),
        r.displayStatus(),
        r.releaseCount(),
        isLocked(r),
        r.updatedAt());
  }

  private static Map<String, String> error(String field, String message) {
    return Map.of("field", field, "message", message);
  }

  private static BusinessException fieldError(String field, String message) {
    return new BusinessException(MsgCode.MSG_A04_01)
        .param("Chi tiết lỗi của ô", message)
        .param("errors", List.of(error(field, message)));
  }
}
