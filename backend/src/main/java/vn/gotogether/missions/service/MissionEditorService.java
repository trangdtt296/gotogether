package vn.gotogether.missions.service;

import java.io.IOException;
import java.io.InputStream;
import java.io.UncheckedIOException;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.nio.ByteBuffer;
import java.time.Clock;
import java.time.Instant;
import java.time.YearMonth;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.HexFormat;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.UUID;
import java.util.regex.Pattern;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;
import vn.gotogether.cities.api.CityApi;
import vn.gotogether.cities.api.CityApi.CitySummary;
import vn.gotogether.missions.dto.request.SaveMissionRequest;
import vn.gotogether.missions.dto.response.MissionDetailResponse;
import vn.gotogether.missions.dto.response.MissionEditorOptionsResponse;
import vn.gotogether.missions.dto.response.MissionImageResponse;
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
import vn.gotogether.shared.storage.FileStorage;

/** ADM-04 Tạo / sửa nhiệm vụ. */
@Service
@RequiredArgsConstructor
@Transactional
public class MissionEditorService {

  static final String ACTION_UPDATE = "MISSION_UPDATE";

  static final int RADIUS_MIN = 30;
  static final int RADIUS_MAX = 500;
  static final long MAX_IMAGE_BYTES = 10L * 1024 * 1024;

  private static final Pattern IMAGE_KEY =
      Pattern.compile("missions/\\d{4}/\\d{2}/[0-9a-f]{32}\\.(jpg|png)");
  private static final DateTimeFormatter KEY_MONTH = DateTimeFormatter.ofPattern("yyyy/MM");

  private final MissionEditorRepository missions;
  private final CityApi cities;
  private final BannedWordApi bannedWords;
  private final SystemParameterApi params;
  private final FileStorage storage;
  private final AdminAuditLogger audit;
  private final Clock clock;

  @Transactional(readOnly = true)
  public MissionEditorOptionsResponse options() {
    return new MissionEditorOptionsResponse(
        params.getInt(ParamKey.MISSION_DEFAULT_RADIUS_M),
        RADIUS_MIN,
        RADIUS_MAX,
        (int) MAX_IMAGE_BYTES,
        params.getInt(ParamKey.MISSION_POINTS_EASY),
        params.getInt(ParamKey.MISSION_POINTS_MEDIUM),
        params.getInt(ParamKey.MISSION_POINTS_HARD));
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
    if ("ARCHIVED".equals(current.displayStatus())) {
      // MSG-A04-06
      throw new BusinessException(MsgCode.MSG_A04_06, HttpStatus.CONFLICT)
          .param("mã nhiệm vụ", current.code());
    }
    boolean locked = isLocked(current);
    Values values = validate(req, current);
    if (locked) {
      // BR-03, AT-02: chỉ tên, mô tả, ảnh được đổi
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

  /** V-04: JPG / PNG ≤ 10 MB, nhận diện theo nội dung file. */
  @Transactional(readOnly = true)
  public MissionImageResponse uploadImage(MultipartFile file) {
    if (file == null || file.isEmpty() || file.getSize() > MAX_IMAGE_BYTES) {
      throw fieldError("image", "Ảnh JPG hoặc PNG, tối đa 10 MB.");
    }
    String ext = detect(file);
    if (ext == null) {
      throw fieldError("image", "Ảnh JPG hoặc PNG, tối đa 10 MB.");
    }
    String key =
        "missions/"
            + YearMonth.now(clock).format(KEY_MONTH)
            + "/"
            + HexFormat.of().formatHex(randomBytes())
            + "."
            + ext;
    try (InputStream in = file.getInputStream()) {
      storage.save(key, in, file.getSize(), "jpg".equals(ext) ? "image/jpeg" : "image/png");
    } catch (IOException e) {
      throw new UncheckedIOException(e);
    }
    return new MissionImageResponse(key, storage.publicUrl(key).orElse(null));
  }

  /** Mở file ảnh đã tải; khóa phải đúng dạng do máy chủ cấp. */
  @Transactional(readOnly = true)
  public InputStream readImage(String key) {
    if (!IMAGE_KEY.matcher(key).matches()) {
      throw new NotFoundException("Không có ảnh");
    }
    try {
      return storage.read(key);
    } catch (RuntimeException e) {
      throw new NotFoundException("Không có ảnh");
    }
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
    boolean unverifiable = Boolean.TRUE.equals(req.hasUnverifiableRule());
    if (unverifiable) {
      // BR-02, AT-01
      difficulty = "EASY";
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
      if (address != null && address.length() > 255) {
        errors.add(error("address", "Địa chỉ tối đa 255 ký tự."));
      }
    }

    // V-04: ảnh
    String image = req.imageKey() == null || req.imageKey().isBlank() ? null : req.imageKey();
    if (image != null
        && !IMAGE_KEY.matcher(image).matches()
        && !(current != null && image.equals(current.image()))) {
      errors.add(error("image", "Ảnh không hợp lệ, hãy tải lại."));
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
        title,
        description,
        city.id(),
        type,
        lat,
        lng,
        radius,
        address,
        difficulty,
        unverifiable,
        image,
        status);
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
        || cur.hasUnverifiableRule() != v.hasUnverifiableRule();
  }

  private static boolean sameDecimal(BigDecimal a, BigDecimal b) {
    return a == null ? b == null : b != null && a.compareTo(b) == 0;
  }

  private static String changedFields(Row cur, Values v) {
    List<String> fields = new ArrayList<>();
    if (!Objects.equals(cur.title(), v.title())) fields.add("tên");
    if (!Objects.equals(cur.description(), v.description())) fields.add("mô tả");
    if (!Objects.equals(cur.image(), v.image())) fields.add("ảnh");
    return fields.isEmpty() ? "không đổi nội dung" : "sửa " + String.join(", ", fields);
  }

  private Row load(long id) {
    return missions
        .find(id, Instant.now(clock))
        .orElseThrow(() -> new NotFoundException("Không có nhiệm vụ " + id));
  }

  private MissionDetailResponse toResponse(Row r) {
    boolean isKey = r.image() != null && IMAGE_KEY.matcher(r.image()).matches();
    String imageUrl =
        isKey
            ? storage.publicUrl(r.image()).orElse(null)
            : r.image() != null && r.image().startsWith("http") ? r.image() : null;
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
        r.hasUnverifiableRule(),
        isKey ? r.image() : null,
        imageUrl,
        r.source(),
        r.proposerName(),
        r.displayStatus(),
        r.releaseCount(),
        isLocked(r),
        "ARCHIVED".equals(r.displayStatus()),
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

  private static byte[] randomBytes() {
    UUID id = UUID.randomUUID();
    return ByteBuffer.allocate(16)
        .putLong(id.getMostSignificantBits())
        .putLong(id.getLeastSignificantBits())
        .array();
  }

  /** "jpg" / "png" theo vài byte đầu file; null nếu không phải. */
  private static String detect(MultipartFile file) {
    byte[] head = new byte[8];
    int read;
    try (InputStream in = file.getInputStream()) {
      read = in.readNBytes(head, 0, head.length);
    } catch (IOException e) {
      return null;
    }
    if (read >= 3
        && (head[0] & 0xFF) == 0xFF
        && (head[1] & 0xFF) == 0xD8
        && (head[2] & 0xFF) == 0xFF) {
      return "jpg";
    }
    if (read >= 8
        && (head[0] & 0xFF) == 0x89
        && head[1] == 'P'
        && head[2] == 'N'
        && head[3] == 'G') {
      return "png";
    }
    return null;
  }
}
