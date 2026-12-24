package vn.gotogether.stamps.service;

import java.time.Clock;
import java.time.Instant;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.stream.Collectors;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.cities.api.CityApi;
import vn.gotogether.cities.api.CityApi.CitySummary;
import vn.gotogether.leaderboard.api.SeasonRankApi;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.shared.error.NotFoundException;
import vn.gotogether.shared.storage.FileStorage;
import vn.gotogether.stamps.dto.request.PosterSettingRequest;
import vn.gotogether.stamps.dto.response.CollectionResponse;
import vn.gotogether.stamps.dto.response.PosterResponse;
import vn.gotogether.stamps.dto.response.PosterResponse.PosterGroup;
import vn.gotogether.stamps.dto.response.PosterResponse.PosterPhoto;
import vn.gotogether.stamps.dto.response.PosterResponse.PosterTemplate;
import vn.gotogether.stamps.repository.PosterRepository;
import vn.gotogether.stamps.repository.PosterRepository.PhotoRow;
import vn.gotogether.stamps.repository.PosterRepository.SeasonRow;
import vn.gotogether.stamps.repository.StampRepository;

/** APP-25 Poster cuối mùa: dữ liệu và lựa chọn của riêng từng người dùng (BR-06). */
@Service
@RequiredArgsConstructor
public class PosterService {

  static final String ASPECT_9X16 = "9x16";

  /** A1: khổ 9:16 dùng 4 ảnh, khổ 1:1 dùng 3 ảnh (app lấy các ảnh đầu). */
  static final int PHOTOS_9X16 = 4;

  private static final Map<String, Integer> DIFFICULTY_RANK =
      Map.of("HARD", 3, "MEDIUM", 2, "EASY", 1);

  private final PosterRepository repository;
  private final StampRepository stamps;
  private final SeasonRankApi ranks;
  private final CityApi cities;
  private final SystemParameterApi params;
  private final AlbumService album;
  private final FileStorage storage;
  private final Clock clock;

  /**
   * @param seasonId {@code null} thì lấy mùa đang diễn ra, không có thì mùa mới nhất người dùng có
   *     tem
   */
  @Transactional(readOnly = true)
  public PosterResponse poster(long userId, long cityId, Long seasonId) {
    Instant now = Instant.now(clock);
    String cityName =
        cities.list().stream()
            .filter(c -> c.id() == cityId)
            .map(CitySummary::name)
            .findFirst()
            .orElseThrow(() -> new NotFoundException("Không tìm thấy thành phố."));
    Long chosen =
        Optional.ofNullable(seasonId)
            .or(() -> stamps.runningSeason(cityId, now))
            .or(
                () ->
                    stamps.seasons(userId, cityId, now).stream()
                        .map(StampRepository.SeasonRow::id)
                        .findFirst())
            .orElse(null);
    int min = params.getInt(ParamKey.COMMUNITY_POSTER_MIN_STAMPS);
    SeasonRow season = chosen == null ? null : repository.season(cityId, chosen).orElse(null);
    List<PosterTemplate> templates = templates();
    if (season == null) {
      return new PosterResponse(
          cityId,
          cityName,
          null,
          null,
          false,
          repository.displayName(userId),
          0,
          0,
          min,
          false,
          null,
          ASPECT_9X16,
          List.of(),
          null,
          List.of(),
          templates,
          chosenTemplate(templates, null));
    }

    int count = repository.stampCount(userId, season.id(), false);
    boolean unlocked = count >= min;
    List<PhotoRow> photos = repository.photos(userId, season.id());
    var setting = repository.setting(userId, season.id(), cityId);
    String aspect = setting.map(PosterRepository.SettingRow::aspect).orElse(ASPECT_9X16);
    List<Long> selected = setting.map(s -> parseIds(s.selectedStampIdsJson())).orElse(null);
    if (selected != null) {
      // Ảnh đã chọn mà nay bị ẩn / hủy thì bỏ; không còn ảnh nào thì quay về tự chọn
      var valid = photos.stream().map(PhotoRow::stampId).collect(Collectors.toSet());
      selected = selected.stream().filter(valid::contains).toList();
      if (selected.isEmpty()) {
        selected = null;
      }
    }
    PosterGroup group =
        unlocked
            ? ranks
                .bestGroup(cityId, season.id(), repository.groupIds(userId, season.id()))
                .map(g -> new PosterGroup(g.name(), g.rank()))
                .orElse(null)
            : null;
    return new PosterResponse(
        cityId,
        cityName,
        season.id(),
        season.name(),
        season.finalized(),
        repository.displayName(userId),
        count,
        repository.stampCount(userId, season.id(), true),
        min,
        unlocked,
        group,
        aspect,
        autoSelect(photos),
        selected,
        photos.stream()
            .map(p -> new PosterPhoto(p.stampId(), p.missionId(), p.difficulty(), p.weekNo()))
            .toList(),
        templates,
        chosenTemplate(
            templates, setting.map(PosterRepository.SettingRow::templateId).orElse(null)));
  }

  /**
   * APP-26 STT 5: các thành phố mà poster đã mở (đủ số tem tối thiểu trong mùa mặc định của APP-25:
   * đang diễn ra, không có thì mùa mới nhất người dùng có tem).
   */
  @Transactional(readOnly = true)
  public List<CollectionResponse.PosterCity> openCities(
      long userId, java.util.Map<Long, String> cityNames) {
    Instant now = Instant.now(clock);
    int min = params.getInt(ParamKey.COMMUNITY_POSTER_MIN_STAMPS);
    List<CollectionResponse.PosterCity> out = new ArrayList<>();
    cityNames.forEach(
        (cityId, name) ->
            Optional.<Long>empty()
                .or(() -> stamps.runningSeason(cityId, now))
                .or(
                    () ->
                        stamps.seasons(userId, cityId, now).stream()
                            .map(StampRepository.SeasonRow::id)
                            .findFirst())
                .filter(id -> repository.season(cityId, id).isPresent())
                .filter(id -> repository.stampCount(userId, id, false) >= min)
                .ifPresent(id -> out.add(new CollectionResponse.PosterCity(cityId, name, id))));
    return out;
  }

  /** BR-03: ưu tiên nhiệm vụ khó hơn, mỗi tuần tối đa 1 ảnh; tối đa 4 ảnh (khổ 1:1 lấy 3 đầu). */
  static List<Long> autoSelect(List<PhotoRow> photos) {
    Map<Integer, PhotoRow> bestOfWeek = new HashMap<>();
    for (PhotoRow p : photos) {
      bestOfWeek.merge(
          p.weekNo(),
          p,
          (a, b) ->
              DIFFICULTY_RANK.getOrDefault(b.difficulty(), 0)
                      > DIFFICULTY_RANK.getOrDefault(a.difficulty(), 0)
                  ? b
                  : a);
    }
    return bestOfWeek.values().stream()
        .sorted(
            Comparator.comparing((PhotoRow p) -> -DIFFICULTY_RANK.getOrDefault(p.difficulty(), 0))
                .thenComparing(PhotoRow::weekNo, Comparator.reverseOrder()))
        .limit(PHOTOS_9X16)
        .map(PhotoRow::stampId)
        .toList();
  }

  /** AC-01, AC-05: lưu khổ và ảnh của riêng người dùng (BR-06), rồi trả poster mới. */
  @Transactional
  public PosterResponse saveSetting(long userId, PosterSettingRequest request) {
    repository
        .season(request.cityId(), request.seasonId())
        .orElseThrow(() -> new NotFoundException("Không tìm thấy mùa."));
    List<Long> ids = request.selectedStampIds();
    if (ids != null) {
      List<PhotoRow> photos = repository.photos(userId, request.seasonId());
      boolean owned =
          photos.stream().map(PhotoRow::stampId).toList().containsAll(ids)
              && ids.stream().distinct().count() == ids.size();
      // A2: tối đa 4 ảnh (khổ 9:16); đủ số ảnh của từng khổ do nút "Xong" của app bảo đảm. Giữ cả
      // danh sách để đổi khổ không mất lựa chọn (poster dùng các ảnh đầu).
      if (!owned || ids.isEmpty() || ids.size() > PHOTOS_9X16) {
        throw new BusinessException(MsgCode.MSG_25_04, HttpStatus.BAD_REQUEST);
      }
    }
    repository.saveSetting(
        userId,
        request.seasonId(),
        request.cityId(),
        request.aspect(),
        ids == null ? null : toJson(ids),
        enabledTemplate(request.templateId()));
    return poster(userId, request.cityId(), request.seasonId());
  }

  /** Ảnh kép riêng tư (NFR-06): chỉ chủ tem xem được (BR-06, BR-07). */
  @Transactional(readOnly = true)
  public AlbumService.PhotoContent photo(long userId, long stampId, boolean thumb) {
    String key =
        repository
            .photoKey(userId, stampId)
            .orElseThrow(() -> new NotFoundException("Ảnh không có trong poster."));
    return album.content(key, thumb);
  }

  private List<PosterTemplate> templates() {
    return repository.basicTemplates().stream()
        // Kho ảnh chưa có địa chỉ công khai thì bỏ mẫu này, không vẽ nhầm thành "Cơ bản"
        .filter(t -> t.portraitKey() == null || publicUrl(t.portraitKey()) != null)
        .map(
            t ->
                new PosterTemplate(
                    t.id(),
                    t.name(),
                    t.textTone(),
                    publicUrl(t.portraitKey()),
                    publicUrl(t.squareKey())))
        .toList();
  }

  private String publicUrl(String key) {
    return key == null ? null : storage.publicUrl(key).orElse(null);
  }

  /** Mẫu đã chọn mà admin vừa tắt thì dùng mẫu đầu tiên đang bật (ADM-20 BR-01 bảo đảm luôn có). */
  private static Long chosenTemplate(List<PosterTemplate> templates, Long chosen) {
    return templates.stream()
        .map(PosterTemplate::id)
        .filter(id -> id.equals(chosen))
        .findFirst()
        .or(() -> templates.stream().map(PosterTemplate::id).findFirst())
        .orElse(null);
  }

  /** Mẫu vừa bị tắt trong lúc người dùng đang chọn thì bỏ qua, giữ mẫu đang lưu. */
  private Long enabledTemplate(Long id) {
    return id != null && repository.basicTemplates().stream().anyMatch(t -> t.id() == id)
        ? id
        : null;
  }

  static List<Long> parseIds(String json) {
    if (json == null || json.isBlank()) {
      return null;
    }
    String body = json.replaceAll("[\\[\\]\\s]", "");
    if (body.isEmpty()) {
      return List.of();
    }
    List<Long> out = new ArrayList<>();
    for (String part : body.split(",")) {
      out.add(Long.parseLong(part));
    }
    return out;
  }

  static String toJson(List<Long> ids) {
    return ids.stream().map(String::valueOf).collect(Collectors.joining(",", "[", "]"));
  }
}
