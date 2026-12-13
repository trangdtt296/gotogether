import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/state/viewed_city.dart';
import 'package:gotogether/features/home/data/home_repository.dart';
import 'package:gotogether/features/home/domain/home_models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app07_home_controller.g.dart';

/// Trạng thái Trang chủ APP-07: dữ liệu theo thành phố đang xem và nhóm đang chọn.
///
/// Không lưu dữ liệu nhiệm vụ trên máy (QĐ-15). Điều hướng do màn hình làm.
@riverpod
class App07HomeController extends _$App07HomeController {
  bool _viewTracked = false;

  @override
  Future<HomeData> build() => _load();

  HomeRepository get _repository => ref.read(homeRepositoryProvider);

  Future<HomeData> _load() async {
    final data = await _repository.load();
    if (!ref.mounted) return data;
    ref.read(viewedCityProvider.notifier).set(data.city.id);
    if (!_viewTracked) {
      _viewTracked = true;
      ref.read(analyticsTrackerProvider).track('home_view', {
        'cityId': data.city.id,
        'hasGroup': data.selectedGroupId != null,
        'completedCount': data.completedCount,
      });
    }
    return data;
  }

  /// AC-09: kéo xuống để tải lại; giữ dữ liệu cũ trên màn hình trong lúc tải.
  Future<void> refresh() async {
    final next = await AsyncValue.guard(_load);
    if (ref.mounted) state = next;
  }

  /// A3 bước 2: quay về từ màn khác; vừa có nhóm mới thì chọn nhóm đó (và thành phố của nó).
  Future<void> reloadAfterReturn() async {
    final before = state.value?.groups.map((g) => g.id).toSet();
    await refresh();
    if (!ref.mounted) return;
    final data = state.value;
    if (before == null || data == null) return;
    final added = data.groups.where((g) => !before.contains(g.id)).firstOrNull;
    if (added != null && added.id != data.selectedGroupId) await _showCity(added.city.id);
  }

  /// AC-04: chọn nhóm khác ở bảng "Đổi nhóm"; thành phố đang xem đổi theo nhóm (BR-04).
  Future<void> selectGroup(HomeGroup group) async {
    ref.read(analyticsTrackerProvider).track('group_switch', {
      'groupCount': state.value?.groups.length ?? 0,
    });
    await _showCity(group.city.id);
  }

  /// APP-08 AC-01, AC-02: chọn thành phố ở bảng. Chọn lại thành phố đang xem thì không tải lại
  /// (BR-05); thành phố chính trong hồ sơ giữ nguyên (BR-02).
  Future<void> selectCity(int cityId, {required bool fromLocation}) async {
    final current = state.value?.city.id;
    if (cityId == current) return;
    ref.read(analyticsTrackerProvider).track('city_change', {
      'from': ?current,
      'to': cityId,
      'source': fromLocation ? 'location' : 'list',
    });
    await _showCity(cityId);
  }

  /// AC-08: bấm "Xem" trên banner thành phố khác.
  Future<void> viewNearbyCity(HomeCity city) => _showCity(city.id);

  Future<void> _showCity(int cityId) async {
    await _repository.chooseCity(cityId);
    if (!ref.mounted) return;
    state = const AsyncLoading<HomeData>();
    await refresh();
  }

  /// AC-05: sự kiện bấm thẻ nhiệm vụ.
  void trackMissionTap(HomeMission mission) {
    ref.read(analyticsTrackerProvider).track('mission_card_tap', {
      'missionId': mission.id,
      'difficulty': mission.difficulty.name,
    });
  }
}

/// A4: banner MSG-07-03 hiện tối đa 1 lần mỗi lần mở app. `true` là đã xem / đã đóng.
@Riverpod(keepAlive: true)
class CityBannerDone extends _$CityBannerDone {
  @override
  bool build() => false;

  void done(String action) {
    state = true;
    ref.read(analyticsTrackerProvider).track('city_banner', {'action': action});
  }
}
