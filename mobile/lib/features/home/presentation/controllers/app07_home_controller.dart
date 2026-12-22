import 'dart:async';

import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/auth/session_repository.dart';
import 'package:gotogether/core/error/app_failure.dart';
import 'package:gotogether/core/network/api_guard.dart';
import 'package:gotogether/core/state/viewed_city.dart';
import 'package:gotogether/features/groups/data/groups_api.dart';
import 'package:gotogether/features/groups/domain/group_models.dart';
import 'package:gotogether/features/home/data/home_repository.dart';
import 'package:gotogether/features/home/domain/home_models.dart';
import 'package:gotogether/features/notifications/data/weekly_reminders.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app07_home_controller.g.dart';

/// Trạng thái Trang chủ APP-07: dữ liệu theo thành phố đang xem và nhóm đang chọn.
///
/// Không lưu dữ liệu nhiệm vụ trên máy (QĐ-15). Điều hướng do màn hình làm.
///
/// Giữ trong bộ nhớ khi chuyển tab để quay về không phải tải lại (A5: chỉ tải lại khi kéo xuống,
/// ở nền quá 5 phút hoặc dữ liệu đã cũ quá 5 phút). Phiên mới thì xóa để không lộ dữ liệu cũ.
@Riverpod(keepAlive: true)
class App07HomeController extends _$App07HomeController {
  bool _viewTracked = false;
  DateTime _loadedAt = DateTime.now();

  /// Dữ liệu đã tải quá lâu (A5, GT-059): màn hình mở lại thì tải lại.
  bool get isStale => DateTime.now().difference(_loadedAt) > const Duration(minutes: 5);

  @override
  Future<HomeData> build() {
    // Đăng nhập lại / phiên hết hạn: bỏ dữ liệu của phiên trước
    ref
      ..watch(sessionStartedProvider)
      ..watch(sessionExpiryProvider);
    return _load();
  }

  HomeRepository get _repository => ref.read(homeRepositoryProvider);

  Future<HomeData> _load() async {
    final data = await _repository.load();
    if (!ref.mounted) return data;
    _loadedAt = DateTime.now();
    ref.read(viewedCityProvider.notifier).set(data.city.id);
    // APP-39 BR-03 (QĐ-82): mở app, đổi thành phố thì đặt lại nhắc tuần trên máy
    unawaited(ref.read(weeklyRemindersProvider).sync(data));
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

  /// AC-04: chọn nhóm khác ở APP-46; thành phố đang xem đổi theo nhóm (BR-04).
  Future<void> selectGroup(MyGroup group) async {
    ref.read(analyticsTrackerProvider).track('group_switch', {
      'fromCityId': ?state.value?.city.id,
      'toCityId': group.cityId,
      'groupCount': state.value?.groups.length ?? 0,
    });
    await _showCity(group.cityId);
  }

  /// APP-46 E2: nhóm [groupId] không còn trong danh sách. Nếu do trưởng nhóm giải tán thì chuyển
  /// sang nhóm còn lại và trả về nhóm đó (để hiện MSG-46-01); ngược lại trả `null`.
  Future<MyGroup?> leaveDissolvedGroup(int groupId) async {
    final MyGroups mine;
    try {
      mine = await guardApi(ref.read(groupsApiProvider).getMyGroups);
    } on AppFailure {
      return null;
    }
    if (!ref.mounted || !mine.dissolvedGroupIds.contains(groupId)) return null;
    final next = mine.groups.firstOrNull;
    if (next != null) await _showCity(next.cityId);
    return next;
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
    // Giữ nguyên dữ liệu cũ trên màn hình, màn hình phủ vòng chờ lên trên trong lúc tải
    final switching = ref.read(homeSwitchingProvider.notifier)..set(true);
    try {
      await _repository.chooseCity(cityId);
      if (!ref.mounted) return;
      await refresh();
    } finally {
      if (ref.mounted) switching.set(false);
    }
  }

  /// AC-05: sự kiện bấm thẻ nhiệm vụ.
  void trackMissionTap(HomeMission mission) {
    ref.read(analyticsTrackerProvider).track('mission_card_tap', {
      'missionId': mission.id,
      'difficulty': mission.difficulty.name,
    });
  }
}

/// Đang đổi thành phố / nhóm: màn hình giữ dữ liệu cũ và phủ vòng chờ lên trên.
@riverpod
class HomeSwitching extends _$HomeSwitching {
  @override
  bool build() => false;

  // ignore: use_setters_to_change_properties -- Notifier không có setter công khai
  void set(bool value) => state = value;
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
