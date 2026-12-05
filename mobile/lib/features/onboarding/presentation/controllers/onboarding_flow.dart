import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/storage/local_prefs_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'onboarding_flow.g.dart';

/// Luồng làm quen 2 bước APP-05 → APP-06: giữ thời điểm bắt đầu (trong bộ nhớ) để tính tổng thời
/// gian cho sự kiện `onboarding_done`, và đánh dấu hoàn tất (APP-06 AC-04).
@Riverpod(keepAlive: true)
class OnboardingFlow extends _$OnboardingFlow {
  @override
  DateTime? build() => null;

  /// Mở APP-05 lần đầu trong phiên chạy app.
  void markStarted() => state ??= DateTime.now();

  /// AC-04 (APP-06) / A4 (đủ 3 quyền, bỏ qua APP-06): lưu cờ hoàn tất, ghi `onboarding_done`, trả
  /// màn hình tiếp theo: link đang chờ nếu có, không thì APP-07.
  Future<String> finish({required int grantedCount}) async {
    final prefs = ref.read(localPrefsStorageProvider);
    await prefs.markOnboardingDone();
    final started = state;
    ref.read(analyticsTrackerProvider).track('onboarding_done', {
      'grantedCount': grantedCount,
      'durationSeconds': started == null ? null : DateTime.now().difference(started).inSeconds,
    });
    state = null;
    final link = await prefs.consumePendingDeepLink();
    return link != null && link.isNotEmpty ? link : Routes.app07Home;
  }
}
