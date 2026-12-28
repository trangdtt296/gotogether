import 'package:gotogether/app/launch/app_launch.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/auth/session_repository.dart';
import 'package:gotogether/core/error/app_failure.dart';
import 'package:gotogether/core/network/api_guard.dart';
import 'package:gotogether/features/auth/data/session_api.dart';
import 'package:gotogether/features/auth/domain/session_models.dart';
import 'package:gotogether/features/settings/data/push_registrar.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'session_check_controller.g.dart';

/// Kiểm tra phiên một lần mỗi lần khởi động app (APP-07 A7, BR-14, BR-15). Vừa đăng nhập / đăng
/// ký trong lần chạy này thì không cần kiểm tra lại.
@Riverpod(keepAlive: true)
class SessionCheck extends _$SessionCheck {
  SessionStatus? _status;

  @override
  Future<SessionGate> build() async {
    final startedNow = ref.watch(sessionStartedProvider) > 0;
    final launchPath = ref.read(launchPathProvider);
    if (startedNow || launchPath == Routes.app02Onboarding || launchPath == Routes.app03Login) {
      return SessionGate.ok;
    }
    try {
      final status = await guardApi(ref.read(sessionApiProvider).getStatus);
      _status = status;
      final gate = SessionGate.of(status);
      if (gate != SessionGate.ok) _track(gate.analyticsValue);
      return gate;
    } on AppFailure catch (e) {
      _track(e.kind == FailureKind.network ? 'network' : 'server_5xx');
      rethrow;
    }
  }

  ConsentUpdate? get consentUpdate => _status?.consentUpdate;

  /// A8 bước 2: lưu đồng ý rồi xét tiếp điều kiện hồ sơ.
  Future<void> agree(ConsentUpdate update) async {
    await guardApi(
      () => ref.read(sessionApiProvider).reconsent({
        'documentIds': [for (final d in update.documents) d.id],
      }),
    );
    _status = _status?.copyWith(consentRequired: false, consentUpdate: null);
    state = AsyncData(SessionGate.of(_status!));
  }

  /// A9: vừa lưu xong hồ sơ ở APP-05. Kết quả kiểm tra lúc mở app đã cũ, giữ nguyên thì APP-07 lại
  /// đưa về APP-05.
  void markProfileCompleted() {
    _status = _status?.copyWith(profileCompleted: true);
    if (state.value == SessionGate.profileIncomplete) state = const AsyncData(SessionGate.ok);
  }

  /// A8 bước 2, E4, E5: xóa phiên trên máy. [callServer] khi người dùng tự đăng xuất.
  Future<void> signOut({bool callServer = false}) async {
    if (callServer) {
      await ref.read(pushRegistrarProvider).unregister();
      try {
        await guardApi(ref.read(sessionApiProvider).logout);
      } on AppFailure {
        // Phiên trên máy chủ tự hết hạn; người dùng vẫn được đăng xuất ngay.
      }
    }
    await ref.read(sessionRepositoryProvider).clear();
  }

  void _track(String result) => ref.read(analyticsTrackerProvider).track('session_check_error', {
    'result': result,
    'screen': 'APP-07',
  });
}
