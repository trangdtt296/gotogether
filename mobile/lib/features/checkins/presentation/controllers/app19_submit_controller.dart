import 'package:dio/dio.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/error/app_failure.dart';
import 'package:gotogether/core/network/api_guard.dart';
import 'package:gotogether/features/checkins/data/checkins_api.dart';
import 'package:gotogether/features/checkins/domain/capture_models.dart';
import 'package:gotogether/features/checkins/domain/checkin_models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app19_submit_controller.g.dart';

/// Kết quả một lần gửi ảnh (APP-19).
sealed class SubmitOutcome {
  const SubmitOutcome();
}

/// AC-01: hợp lệ, mở APP-20.
class SubmitDone extends SubmitOutcome {
  const SubmitDone(this.result);
  final SubmitResult result;
}

/// E3, MSG-19-03: mất mạng, giữ ảnh để thử lại (BR-06).
class SubmitNetworkError extends SubmitOutcome {
  const SubmitNetworkError();
}

/// E4, MSG-19-04: máy chủ lỗi, giữ ảnh để thử lại.
class SubmitServerError extends SubmitOutcome {
  const SubmitServerError();
}

/// Máy chủ từ chối theo MSG-21-xx: mở APP-21 (V-01..V-04, V-07).
class SubmitRejected extends SubmitOutcome {
  const SubmitRejected(this.msgCode, [this.params = const {}]);
  final String msgCode;
  final Map<String, dynamic> params;
}

/// Ảnh chưa đủ số khuôn mặt theo máy chủ (MSG-18-04): quay lại chụp.
class SubmitFaceReject extends SubmitOutcome {
  const SubmitFaceReject();
}

/// Đang gửi ảnh (khóa bấm lặp, AC-01).
@riverpod
class App19Submitting extends _$App19Submitting {
  @override
  bool build() => false;

  /// Gửi ảnh kép lên máy chủ. Hạn do máy chủ quyết định (BR-05), giờ máy chỉ để thống kê.
  Future<SubmitOutcome> submit(App18Args args, DualPhoto photo, {required int secondsLeft}) async {
    if (state) return const SubmitServerError();
    state = true;
    ref.read(analyticsTrackerProvider).track('photo_submit', {'secondsLeft': secondsLeft});
    try {
      final file = await MultipartFile.fromFile(photo.path, filename: 'photo.jpg');
      final result = await guardApi(
        () => ref.read(checkinsApiProvider).submit(args.attemptId, photo.faceCount, file),
      );
      return SubmitDone(result);
    } on AppFailure catch (f) {
      final code = f.msgCode;
      if (f.kind == FailureKind.network) return const SubmitNetworkError();
      if (code == 'MSG-18-04') return const SubmitFaceReject();
      if (code != null && code.startsWith('MSG-21')) return SubmitRejected(code, f.params);
      return const SubmitServerError();
    } finally {
      if (ref.mounted) state = false;
    }
  }
}
