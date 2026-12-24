package vn.gotogether.stamps;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyLong;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import java.time.Clock;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import vn.gotogether.cities.api.CityApi;
import vn.gotogether.cities.api.CityApi.CitySummary;
import vn.gotogether.leaderboard.api.SeasonRankApi;
import vn.gotogether.leaderboard.api.SeasonRankApi.BestGroup;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.shared.storage.FileStorage;
import vn.gotogether.stamps.dto.request.PosterSettingRequest;
import vn.gotogether.stamps.dto.response.PosterResponse;
import vn.gotogether.stamps.repository.PosterRepository;
import vn.gotogether.stamps.repository.PosterRepository.PhotoRow;
import vn.gotogether.stamps.repository.PosterRepository.SeasonRow;
import vn.gotogether.stamps.repository.PosterRepository.SettingRow;
import vn.gotogether.stamps.repository.PosterRepository.TemplateRow;
import vn.gotogether.stamps.repository.StampRepository;
import vn.gotogether.stamps.service.AlbumService;
import vn.gotogether.stamps.service.PosterService;

/** APP-25 Poster cuối mùa: dữ liệu poster, ảnh tự chọn, lựa chọn riêng từng người. */
class PosterServiceTest {

  private static final Instant NOW = Instant.parse("2026-12-16T03:00:00Z");

  PosterRepository repository = mock(PosterRepository.class);
  StampRepository stamps = mock(StampRepository.class);
  SeasonRankApi ranks = mock(SeasonRankApi.class);
  CityApi cities = mock(CityApi.class);
  SystemParameterApi params = mock(SystemParameterApi.class);
  PosterService service;

  @BeforeEach
  void setUp() {
    service =
        new PosterService(
            repository,
            stamps,
            ranks,
            cities,
            params,
            mock(AlbumService.class),
            mock(FileStorage.class),
            Clock.fixed(NOW, ZoneOffset.UTC));
    when(cities.list()).thenReturn(List.of(new CitySummary(2, "DN", "Đà Nẵng", "ĐN")));
    when(params.getInt(ParamKey.COMMUNITY_POSTER_MIN_STAMPS)).thenReturn(2);
    when(stamps.runningSeason(2L, NOW)).thenReturn(Optional.of(5L));
    when(repository.season(2L, 5L)).thenReturn(Optional.of(new SeasonRow(5, "Mùa 3", false)));
    when(repository.displayName(1L)).thenReturn("Minh Anh");
    when(repository.stampCount(1L, 5L, false)).thenReturn(3);
    when(repository.stampCount(1L, 5L, true)).thenReturn(0);
    when(repository.basicTemplates())
        .thenReturn(List.of(new TemplateRow(1, "Cơ bản", "DARK", null, null)));
    when(repository.groupIds(1L, 5L)).thenReturn(List.of(7L, 8L));
    when(repository.photos(1L, 5L))
        .thenReturn(
            List.of(
                photo(1, "EASY", 1),
                photo(2, "HARD", 2),
                photo(3, "EASY", 2),
                photo(4, "MEDIUM", 3)));
  }

  private static PhotoRow photo(long stampId, String difficulty, int week) {
    return new PhotoRow(
        stampId, 100 + stampId, difficulty, week, NOW.minusSeconds(86_400L * (10 - week)));
  }

  @Test
  void AT_01_APP25_underThresholdPosterIsLocked() {
    when(repository.stampCount(1L, 5L, false)).thenReturn(1);

    PosterResponse p = service.poster(1L, 2L, null);

    assertThat(p.unlocked()).isFalse();
    assertThat(p.stampCount()).isEqualTo(1);
    assertThat(p.minStamps()).isEqualTo(2);
    assertThat(p.group()).isNull();
  }

  @Test
  void AT_02_APP25_unlockedPosterDefaultsTo9x16BasicTemplate() {
    PosterResponse p = service.poster(1L, 2L, null);

    assertThat(p.unlocked()).isTrue();
    assertThat(p.aspect()).isEqualTo("9x16");
    assertThat(p.displayName()).isEqualTo("Minh Anh");
    assertThat(p.cityName()).isEqualTo("Đà Nẵng");
    assertThat(p.seasonName()).isEqualTo("Mùa 3");
    assertThat(p.selectedStampIds()).isNull();
    assertThat(p.templates())
        .extracting(PosterResponse.PosterTemplate::name)
        .containsExactly("Cơ bản");
  }

  @Test
  void AT_03_APP25_runningSeasonIsNotFinalizedAndFollowsLiveData() {
    assertThat(service.poster(1L, 2L, null).finalized()).isFalse();

    when(repository.stampCount(1L, 5L, false)).thenReturn(4);
    assertThat(service.poster(1L, 2L, null).stampCount()).isEqualTo(4);
  }

  @Test
  void AT_04_APP25_finalizedSeasonIsSummaryAndOpenedByIdAfterTheSeasonEnds() {
    when(stamps.runningSeason(2L, NOW)).thenReturn(Optional.empty());
    when(stamps.seasons(1L, 2L, NOW))
        .thenReturn(List.of(new StampRepository.SeasonRow(5, "Mùa 3")));
    when(repository.season(2L, 5L)).thenReturn(Optional.of(new SeasonRow(5, "Mùa 3", true)));

    PosterResponse p = service.poster(1L, 2L, null);

    assertThat(p.finalized()).isTrue();
    assertThat(p.seasonId()).isEqualTo(5);
  }

  @Test
  void AT_05_APP25_posterCarriesBestGroupEvenIfLeftAndNoOtherMemberInfo() {
    when(ranks.bestGroup(2L, 5L, List.of(7L, 8L)))
        .thenReturn(Optional.of(new BestGroup(7, "Nhóm X", 5, 80)));

    PosterResponse p = service.poster(1L, 2L, null);

    assertThat(p.group().name()).isEqualTo("Nhóm X");
    assertThat(p.group().rank()).isEqualTo(5);
    assertThat(p.rareStampCount()).isZero();
    // Chỉ có số liệu của chính người dùng, không có danh sách thành viên khác
    assertThat(PosterResponse.class.getRecordComponents())
        .extracting(c -> c.getName())
        .doesNotContain("members", "phone", "email");
  }

  @Test
  void AT_06_APP25_groupMissingFromRankingGivesNoGroupLine() {
    when(ranks.bestGroup(anyLong(), anyLong(), any())).thenReturn(Optional.empty());

    assertThat(service.poster(1L, 2L, null).group()).isNull();
  }

  @Test
  void AT_07_APP25_autoSelectPrefersHarderMissionAndOnePhotoPerWeek() {
    // Tuần 2 có ảnh Khó (2) và Dễ (3): chỉ lấy ảnh Khó
    List<Long> ids = service.poster(1L, 2L, null).autoStampIds();

    assertThat(ids).containsExactly(2L, 4L, 1L);
    assertThat(ids).doesNotContain(3L);
  }

  @Test
  void AT_08_APP25_autoSelectHasAtMostFourPhotos() {
    List<PhotoRow> many =
        List.of(
            photo(1, "HARD", 1),
            photo(2, "HARD", 2),
            photo(3, "HARD", 3),
            photo(4, "HARD", 4),
            photo(5, "HARD", 5),
            photo(6, "EASY", 6));
    when(repository.photos(1L, 5L)).thenReturn(many);

    assertThat(service.poster(1L, 2L, null).autoStampIds()).hasSize(4);
  }

  @Test
  void AT_09_APP25_fewerPhotosThanSlotsGivesFewerIdsForTheAppToFillWithStamps() {
    when(repository.photos(1L, 5L)).thenReturn(List.of(photo(1, "EASY", 1), photo(2, "EASY", 2)));

    assertThat(service.poster(1L, 2L, null).autoStampIds()).hasSize(2);
  }

  @Test
  void AT_10_APP25_savingRejectsTooManyUnownedOrEmptyPhotosAndKeepsTheListOnAspectChange() {
    when(repository.photos(1L, 5L))
        .thenReturn(
            List.of(
                photo(1, "EASY", 1),
                photo(2, "EASY", 2),
                photo(3, "EASY", 3),
                photo(4, "EASY", 4),
                photo(5, "EASY", 5)));

    // Tối đa 4 ảnh; ảnh không phải của người dùng và danh sách rỗng bị từ chối
    assertThat(
            rejected(new PosterSettingRequest(2L, 5L, "9x16", List.of(1L, 2L, 3L, 4L, 5L), null)))
        .isEqualTo(MsgCode.MSG_25_04);
    assertThat(rejected(new PosterSettingRequest(2L, 5L, "1x1", List.of(1L, 2L, 99L), null)))
        .isEqualTo(MsgCode.MSG_25_04);
    assertThat(rejected(new PosterSettingRequest(2L, 5L, "1x1", List.of(), null)))
        .isEqualTo(MsgCode.MSG_25_04);
    verify(repository, never()).saveSetting(anyLong(), anyLong(), anyLong(), any(), any(), any());

    service.saveSetting(1L, new PosterSettingRequest(2L, 5L, "1x1", List.of(3L, 1L, 2L), null));
    verify(repository).saveSetting(1L, 5L, 2L, "1x1", "[3,1,2]", null);
    // Đổi sang 9:16 vẫn giữ nguyên danh sách đã chọn
    service.saveSetting(
        1L, new PosterSettingRequest(2L, 5L, "9x16", List.of(3L, 1L, 2L, 4L), null));
    verify(repository).saveSetting(1L, 5L, 2L, "9x16", "[3,1,2,4]", null);
  }

  @Test
  void AT_11_APP25_autoPickClearsSelectionAndSavedOrderIsReturned() {
    service.saveSetting(1L, new PosterSettingRequest(2L, 5L, "9x16", null, null));
    verify(repository).saveSetting(1L, 5L, 2L, "9x16", null, null);

    when(repository.setting(1L, 5L, 2L))
        .thenReturn(Optional.of(new SettingRow("1x1", "[4,2,1]", null)));
    PosterResponse p = service.poster(1L, 2L, null);
    assertThat(p.aspect()).isEqualTo("1x1");
    assertThat(p.selectedStampIds()).containsExactly(4L, 2L, 1L);
  }

  @Test
  void AT_12_APP25_photosIncludeStampsEarnedInGroupsTheUserLeft() {
    // Truy vấn ảnh theo tem của người dùng, không theo nhóm hiện tại (BR-07)
    assertThat(service.poster(1L, 2L, null).photos()).hasSize(4);
  }

  @Test
  void AT_13_APP25_mvpOnlyOffersBasicTemplate() {
    assertThat(service.poster(1L, 2L, null).templates()).hasSize(1);
    verify(repository).basicTemplates();
  }

  @Test
  void AT_16_APP25_settingsAreSavedPerUserAndOtherUsersPosterIsUntouched() {
    service.saveSetting(1L, new PosterSettingRequest(2L, 5L, "1x1", null, null));
    verify(repository).saveSetting(1L, 5L, 2L, "1x1", null, null);

    // Người dùng 2 vẫn đọc cài đặt của riêng mình (mặc định 9:16)
    when(repository.displayName(2L)).thenReturn("Bình");
    when(repository.stampCount(2L, 5L, false)).thenReturn(2);
    when(repository.photos(2L, 5L)).thenReturn(List.of());
    PosterResponse other = service.poster(2L, 2L, null);
    assertThat(other.aspect()).isEqualTo("9x16");
    verify(repository, never()).saveSetting(eq(2L), anyLong(), anyLong(), any(), any(), any());
  }

  @Test
  void APP26_openCitiesListsOnlyCitiesWithEnoughStampsInTheirDefaultSeason() {
    // Đà Nẵng (2): mùa 5 đủ 3 tem; Hà Nội (1): mùa 6 mới 1 tem; Huế (3): chưa có mùa
    when(stamps.runningSeason(1L, NOW)).thenReturn(Optional.of(6L));
    when(repository.season(1L, 6L)).thenReturn(Optional.of(new SeasonRow(6, "Mùa 1", false)));
    when(repository.stampCount(1L, 6L, false)).thenReturn(1);
    when(stamps.runningSeason(3L, NOW)).thenReturn(Optional.empty());
    when(stamps.seasons(1L, 3L, NOW)).thenReturn(List.of());

    var open =
        service.openCities(
            1L,
            new java.util.LinkedHashMap<>(java.util.Map.of(2L, "Đà Nẵng")) {
              {
                put(1L, "Hà Nội");
                put(3L, "Huế");
              }
            });

    assertThat(open).hasSize(1);
    assertThat(open.getFirst().cityId()).isEqualTo(2);
    assertThat(open.getFirst().seasonId()).isEqualTo(5);
  }

  @Test
  void selectedPhotosThatAreNoLongerValidFallBackToAutoSelect() {
    when(repository.setting(1L, 5L, 2L))
        .thenReturn(Optional.of(new SettingRow("9x16", "[77,78]", null)));

    assertThat(service.poster(1L, 2L, null).selectedStampIds()).isNull();
  }

  private MsgCode rejected(PosterSettingRequest request) {
    return org.junit.jupiter.api.Assertions.assertThrows(
            BusinessException.class, () -> service.saveSetting(1L, request))
        .getMsgCode();
  }
}
