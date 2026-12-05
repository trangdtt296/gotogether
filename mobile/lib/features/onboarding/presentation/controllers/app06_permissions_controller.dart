import 'dart:async';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/permissions/app_permissions.dart';
import 'package:gotogether/features/onboarding/presentation/controllers/onboarding_flow.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app06_permissions_controller.freezed.dart';
part 'app06_permissions_controller.g.dart';

@freezed
abstract class App06State with _$App06State {
  const factory App06State({
    /// Đang đọc trạng thái lần đầu (V-01).
    @Default(true) bool loading,
    @Default(<AppPermission, AppPermissionState>{}) Map<AppPermission, AppPermissionState> states,

    /// Quyền đang chờ người dùng chọn trong hộp thoại của hệ điều hành.
    AppPermission? requesting,

    /// Đang chuyển sang màn hình tiếp theo (chặn bấm lặp "Bắt đầu chơi").
    @Default(false) bool finishing,
  }) = _App06State;

  const App06State._();

  AppPermissionState stateOf(AppPermission p) => states[p] ?? AppPermissionState.notAsked;

  int get grantedCount => states.values.where((s) => s == AppPermissionState.granted).length;
}

/// Điều phối APP-06 Xin quyền truy cập: đọc trạng thái 3 quyền từ hệ điều hành (V-01, BR-08), xin
/// từng quyền khi bấm "Cho phép" (AC-01, BR-04), mở Cài đặt (AC-02), hoàn tất luồng làm quen (AC-04).
@riverpod
class App06PermissionsController extends _$App06PermissionsController {
  /// Quyền người dùng đã từ chối trong hộp thoại ở lần mở màn hình này (BR-05: Android vẫn báo "chưa
  /// hỏi" sau lần từ chối đầu, thẻ vẫn phải hiện "Đã từ chối").
  final _deniedInSession = <AppPermission>{};
  bool _viewTracked = false;

  @override
  App06State build() {
    unawaited(Future.microtask(refresh));
    return const App06State();
  }

  AppPermissions get _permissions => ref.read(appPermissionsProvider);
  AnalyticsTracker get _analytics => ref.read(analyticsTrackerProvider);

  /// V-01, AC-03, BR-08: đọc lại trạng thái 3 quyền (mở màn hình, quay lại app từ Cài đặt).
  Future<void> refresh() async {
    final states = {
      for (final p in AppPermission.values)
        p: await _permissions.read(p, deniedInSession: _deniedInSession.contains(p)),
    };
    if (!ref.mounted) return;
    state = state.copyWith(loading: false, states: states);
    if (!_viewTracked) {
      _viewTracked = true;
      _analytics.track('permission_view', {
        for (final e in states.entries) e.key.analyticsValue: e.value.analyticsValue,
      });
    }
  }

  /// AC-01: gọi hộp thoại của hệ điều hành cho đúng quyền này, cập nhật thẻ theo kết quả.
  Future<void> request(AppPermission p) async {
    if (state.requesting != null || state.finishing) return;
    state = state.copyWith(requesting: p);
    try {
      final result = await _permissions.request(p);
      if (!ref.mounted) return;
      if (result == AppPermissionState.denied) {
        _deniedInSession.add(p);
      } else {
        _deniedInSession.remove(p);
      }
      state = state.copyWith(states: {...state.states, p: result});
      _analytics.track('permission_result', {
        'permission': p.analyticsValue,
        'result': result.analyticsValue,
      });
    } finally {
      if (ref.mounted) state = state.copyWith(requesting: null);
    }
  }

  /// AC-02: mở trang cài đặt của GoTogether. Quay lại app thì màn hình gọi [refresh] (AC-03).
  Future<void> openSettings() => _permissions.openSettings();

  /// AC-04, AC-05, A1: đánh dấu hoàn tất luồng làm quen, trả màn hình tiếp theo; `null` nếu đang
  /// chuyển rồi. Không quyền nào bắt buộc (BR-02).
  Future<String?> finish() async {
    if (state.finishing) return null;
    state = state.copyWith(finishing: true);
    return await ref.read(onboardingFlowProvider.notifier).finish(grantedCount: state.grantedCount);
  }
}
