import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/features/home/data/home_repository.dart';
import 'package:gotogether/features/home/domain/home_models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app07_home_controller.g.dart';

/// Trạng thái Trang chủ APP-07: dữ liệu theo thành phố đang xem và nhóm đang chọn.
///
/// Không lưu dữ liệu nhiệm vụ trên máy (QĐ-15). Điều hướng do màn hình làm.
@riverpod
class App07HomeController extends _$App07HomeController {
  // TODO(KAN-42): lưu thành phố / nhóm đang chọn trên máy (BR-01, AC-04).
  int? _cityId;
  int? _groupId;
  bool _viewTracked = false;

  @override
  Future<HomeData> build() => _load();

  Future<HomeData> _load() async {
    final data = await ref.read(homeRepositoryProvider).load(cityId: _cityId, groupId: _groupId);
    _cityId = data.city.id;
    _groupId = data.selectedGroupId;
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
    state = await AsyncValue.guard(_load);
  }

  /// AC-04: chọn nhóm khác ở bảng "Đổi nhóm"; thành phố đang xem đổi theo nhóm (BR-04).
  Future<void> selectGroup(HomeGroup group) async {
    ref.read(analyticsTrackerProvider).track('group_switch', {
      'groupCount': state.value?.groups.length ?? 0,
    });
    _groupId = group.id;
    _cityId = group.city.id;
    state = const AsyncLoading<HomeData>();
    state = await AsyncValue.guard(_load);
  }

  /// AC-05: sự kiện bấm thẻ nhiệm vụ.
  void trackMissionTap(HomeMission mission) {
    ref.read(analyticsTrackerProvider).track('mission_card_tap', {
      'missionId': mission.id,
      'difficulty': mission.difficulty.name,
    });
  }
}
