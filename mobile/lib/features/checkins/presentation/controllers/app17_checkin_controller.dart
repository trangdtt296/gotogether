import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/error/app_failure.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/network/api_guard.dart';
import 'package:gotogether/core/permissions/app_permissions.dart';
import 'package:gotogether/features/checkins/data/checkins_api.dart';
import 'package:gotogether/features/checkins/domain/checkin_models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app17_checkin_controller.g.dart';

/// Sai số tối đa để bật nút (V-02). Chỉ để trải nghiệm tốt hơn: máy chủ kiểm tra lại theo tham số
/// `mission.checkin_max_accuracy_m` (ADM-22).
const checkinMaxAccuracyM = 50.0;

/// BR-04: chỉ đọc vị trí khi màn hình còn mở. Tách ra provider để test thay được.
@Riverpod(keepAlive: true)
Stream<Position> Function() checkinPositionSource(Ref ref) =>
    () => Geolocator.getPositionStream(locationSettings: const LocationSettings());

/// Một lần đọc vị trí (APP-17 BR-04): chỉ giữ trong bộ nhớ khi màn hình mở.
@immutable
class CheckinFix {
  const CheckinFix({
    required this.latitude,
    required this.longitude,
    required this.accuracyM,
    required this.mocked,
  });

  final double latitude;
  final double longitude;
  final double accuracyM;
  final bool mocked;
}

@immutable
class CheckinState {
  const CheckinState({
    this.permission,
    this.fix,
    this.weakSignal = false,
    this.submitting = false,
    this.failure,
  });

  /// `null` khi đang kiểm tra quyền (V-01).
  final AppPermissionState? permission;
  final CheckinFix? fix;

  /// V-02, MSG-17-02: quá 20 giây vẫn chưa có vị trí đủ chính xác.
  final bool weakSignal;
  final bool submitting;

  /// Lỗi lần gửi gần nhất: mạng (MSG-17-04), máy chủ (MSG-17-03) hoặc từ chối (MSG-21-xx).
  final AppFailure? failure;

  bool get preciseEnough => fix != null && fix!.accuracyM <= checkinMaxAccuracyM;

  CheckinState copyWith({
    AppPermissionState? permission,
    CheckinFix? fix,
    bool? weakSignal,
    bool? submitting,
    AppFailure? failure,
    bool clearFailure = false,
  }) => CheckinState(
    permission: permission ?? this.permission,
    fix: fix ?? this.fix,
    weakSignal: weakSignal ?? this.weakSignal,
    submitting: submitting ?? this.submitting,
    failure: clearFailure ? null : (failure ?? this.failure),
  );
}

/// APP-17 Check-in vị trí: quyền → vị trí chính xác → gửi check-in.
@riverpod
class App17Checkin extends _$App17Checkin {
  StreamSubscription<Position>? _sub;
  Timer? _weakTimer;

  @override
  CheckinState build(int missionId) {
    ref.onDispose(_stop); // BR-04, AC-05: rời màn hình thì dừng lấy vị trí
    ref.read(analyticsTrackerProvider).track('checkin_view', {'missionId': missionId});
    unawaited(Future.microtask(refreshPermission));
    return const CheckinState();
  }

  void _stop() {
    unawaited(_sub?.cancel());
    _sub = null;
    _weakTimer?.cancel();
  }

  /// V-01: đọc lại quyền (cả khi quay lại từ Cài đặt, AC-04). Chưa hỏi thì hỏi.
  Future<void> refreshPermission() async {
    final perms = ref.read(appPermissionsProvider);
    var permission = await perms.read(AppPermission.location);
    if (permission == AppPermissionState.notAsked) {
      permission = await perms.request(AppPermission.location);
    }
    if (!ref.mounted) return;
    state = state.copyWith(permission: permission);
    if (permission == AppPermissionState.granted) {
      _start();
    } else {
      _stop();
      ref.read(analyticsTrackerProvider).track('checkin_blocked', {'reason': 'permission'});
    }
  }

  void _start() {
    if (_sub != null) return;
    _weakTimer = Timer(const Duration(seconds: 20), () {
      if (ref.mounted && !state.preciseEnough) state = state.copyWith(weakSignal: true);
    });
    _sub = ref.read(checkinPositionSourceProvider)().listen(_onPosition, onError: (Object _) {});
  }

  void _onPosition(Position p) {
    final fix = CheckinFix(
      latitude: p.latitude,
      longitude: p.longitude,
      accuracyM: p.accuracy,
      // BR-05: chỉ Android báo được vị trí giả lập
      mocked: !kIsWeb && Platform.isAndroid && p.isMocked,
    );
    state = state.copyWith(
      fix: fix,
      weakSignal: fix.accuracyM > checkinMaxAccuracyM && state.weakSignal,
    );
  }

  /// AC-01, AC-08: gửi check-in. Trả kết quả khi hợp lệ, ngược lại để lỗi trong state.
  Future<CheckinResult?> submit(int groupId) async {
    final fix = state.fix;
    if (fix == null || state.submitting) return null;
    state = state.copyWith(submitting: true, clearFailure: true);
    final tracker = ref.read(analyticsTrackerProvider);
    try {
      final result = await guardApi(
        () => ref.read(checkinsApiProvider).checkin(missionId, {
          'groupId': groupId,
          'latitude': fix.latitude,
          'longitude': fix.longitude,
          'accuracyM': fix.accuracyM,
          'mocked': fix.mocked,
        }),
      );
      tracker.track('checkin_submit', {
        'missionId': missionId,
        'distance': result.distanceM,
        'accuracy': fix.accuracyM,
        'result': 'ok',
      });
      if (ref.mounted) state = state.copyWith(submitting: false);
      return result;
    } on AppFailure catch (f) {
      tracker.track('checkin_submit', {
        'missionId': missionId,
        'accuracy': fix.accuracyM,
        'result': f.msgCode ?? f.kind.name,
      });
      if (f.msgCode?.startsWith('MSG-21') ?? false) {
        tracker.track('checkin_blocked', {'reason': f.msgCode});
      }
      if (ref.mounted) state = state.copyWith(submitting: false, failure: f);
      return null;
    }
  }

  void clearFailure() => state = state.copyWith(clearFailure: true);
}

/// Lỗi máy chủ không thuộc MSG-21-xx: MSG-17-03. Riêng MSG-17-02 giữ nguyên: mức sai số của máy chủ
/// (ADM-22) có thể chặt hơn [checkinMaxAccuracyM].
String failureCode(AppFailure f) {
  if (f.kind == FailureKind.network) return MsgCode.MSG_17_04;
  final code = f.msgCode;
  if (code != null && (code.startsWith('MSG-21') || code == MsgCode.MSG_17_02)) return code;
  return MsgCode.MSG_17_03;
}
