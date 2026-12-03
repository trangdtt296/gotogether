import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/storage/local_prefs_storage.dart';
import 'package:gotogether/features/onboarding/domain/onboarding_page.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app02_onboarding_controller.g.dart';

/// Trạng thái APP-02: trang đang xem (0..2) theo cách mở.
///
/// Không gọi API (BR-06: hoạt động không cần mạng). Điều hướng do màn hình làm sau khi
/// các hàm `skip` / `finish` trả về.
@riverpod
class App02OnboardingController extends _$App02OnboardingController {
  final Stopwatch _watch = Stopwatch();

  @override
  int build(OnboardingSource source) {
    _watch.start();
    ref.onDispose(_watch.stop);
    return 0;
  }

  int get pageCount => onboardingPages.length;

  bool get isLastPage => state == pageCount - 1;

  /// Gọi mỗi khi một trang hiện ra (kể cả trang 1 lúc mở màn hình).
  void onPageShown(int index) {
    state = index;
    // Sự kiện onboarding_view: số trang 1–3, cách mở launch / settings.
    ref.read(analyticsTrackerProvider).track('onboarding_view', {
      'page': index + 1,
      'source': source.name,
    });
  }

  /// AC-04: bấm "Bỏ qua" ở trang 1 hoặc 2.
  Future<void> skip() async {
    ref.read(analyticsTrackerProvider).track('onboarding_skip', {'page': state + 1});
    await _markSeenIfFirstRun();
  }

  /// AC-05 "Bắt đầu" (cách mở 1) / AC-06 "Đã hiểu" (cách mở 2).
  Future<void> finish() async {
    ref.read(analyticsTrackerProvider).track('onboarding_complete', {
      'source': source.name,
      'durationSec': _watch.elapsed.inSeconds,
    });
    await _markSeenIfFirstRun();
  }

  /// BR-02, V-01: chỉ lưu cờ ở cách mở 1; lưu xong mới chuyển màn hình.
  /// Lưu thất bại vẫn cho đi tiếp, không hiện thông báo (lần sau có thể thấy lại APP-02).
  /// Link đang chờ mở (luồng A4) không bị đụng tới, APP-03 / APP-05 mở sau khi đăng nhập.
  Future<void> _markSeenIfFirstRun() async {
    if (source != OnboardingSource.launch) return;
    try {
      await ref.read(localPrefsStorageProvider).markOnboardingSeen();
    } on Object {
      // V-01: bỏ qua lỗi lưu cờ.
    }
  }
}
