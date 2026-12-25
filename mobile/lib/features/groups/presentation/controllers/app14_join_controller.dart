import 'dart:async';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/error/app_failure.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/network/api_guard.dart';
import 'package:gotogether/core/storage/local_prefs_storage.dart';
import 'package:gotogether/features/groups/data/groups_api.dart';
import 'package:gotogether/features/groups/domain/group_models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app14_join_controller.freezed.dart';
part 'app14_join_controller.g.dart';

/// BR-01: mã nhóm 6 ký tự.
const groupCodeLength = 6;

@freezed
abstract class App14State with _$App14State {
  const factory App14State({
    /// Mã đã tìm thấy nhóm, dùng để gửi yêu cầu.
    String? code,
    GroupPreview? preview,

    /// STT 7: lỗi dưới ô mã.
    String? codeError,
    @Default(false) bool busy,

    /// Đã gửi yêu cầu: hiện màn chờ duyệt (STT 9).
    @Default(false) bool sent,
    ErrorBanner? banner,
  }) = _App14State;
}

/// Việc màn hình phải làm tiếp sau khi tìm nhóm hoặc gửi yêu cầu.
sealed class JoinOutcome {
  const JoinOutcome();
}

/// Không có gì thêm, state đã đủ.
class JoinDone extends JoinOutcome {
  const JoinDone();
}

/// A2: đã là thành viên.
class JoinAlreadyMember extends JoinOutcome {
  const JoinAlreadyMember(this.groupId);

  final int groupId;
}

/// Popup lỗi.
class JoinAlert extends JoinOutcome {
  const JoinAlert({required this.title, required this.body});

  final String title;
  final String body;
}

/// APP-14 Tham gia nhóm bằng mã (QĐ-76).
@riverpod
class App14JoinController extends _$App14JoinController {
  @override
  App14State build() => const App14State();

  GroupsApi get _api => ref.read(groupsApiProvider);

  void _track(String event, [Map<String, Object?> params = const {}]) =>
      ref.read(analyticsTrackerProvider).track(event, params);

  Future<JoinGroupRequest> _request(String code, {int? leaveGroupId, int? successorId}) async =>
      JoinGroupRequest(
        code: code,
        deviceId: await ref.read(localPrefsStorageProvider).readOrCreateDeviceId(), // BR-07
        leaveGroupId: leaveGroupId,
        successorId: successorId,
      );

  /// A1: gõ mã thì ẩn lỗi.
  void onCodeChanged() {
    if (state.codeError != null) state = state.copyWith(codeError: null);
  }

  /// AC-02: bấm "Tìm nhóm".
  Future<JoinOutcome> find(String code) async {
    if (state.busy) return const JoinDone();
    // V-01
    if (code.length != groupCodeLength) {
      state = state.copyWith(codeError: msgBody(MsgCode.MSG_14_02));
      return const JoinDone();
    }
    state = state.copyWith(busy: true, banner: null, codeError: null);
    try {
      final body = await _request(code);
      final preview = await guardApi(() => _api.previewJoin(body));
      if (!ref.mounted) return const JoinDone();
      if (preview.alreadyMember) return JoinAlreadyMember(preview.id);
      state = state.copyWith(code: code, preview: preview);
      return const JoinDone();
    } on AppFailure catch (f) {
      return ref.mounted ? _fail(f) : const JoinDone();
    } finally {
      if (ref.mounted) state = state.copyWith(busy: false);
    }
  }

  /// A4: những người có thể nhận quyền trưởng nhóm ở nhóm cũ. Rỗng: không cần chuyển quyền;
  /// `null`: chưa tải được, đã hiện banner lỗi.
  Future<List<ManagedMember>?> successors(int groupId) async {
    if (state.busy) return null;
    state = state.copyWith(busy: true, banner: null);
    try {
      final group = await guardApi(() => _api.getManage(groupId));
      return group.leader ? group.others : const [];
    } on AppFailure catch (f) {
      // Vừa không còn ở nhóm cũ: không phải chuyển quyền nữa
      if (f.msgCode == MsgCode.MSG_15_01) return const [];
      if (ref.mounted) {
        state = state.copyWith(
          banner: f.kind == FailureKind.network ? ErrorBanner.network : ErrorBanner.forUnhandled(f),
        );
      }
      return null;
    } finally {
      if (ref.mounted) state = state.copyWith(busy: false);
    }
  }

  /// AC-01. [leaveGroupId] là nhóm cũ đã đồng ý rời ở MSG-14-07, [successorId] là người nhận quyền
  /// trưởng nhóm của nhóm đó (A4).
  Future<JoinOutcome> send({int? leaveGroupId, int? successorId}) async {
    final code = state.code;
    final preview = state.preview;
    if (state.busy || code == null || preview == null) return const JoinDone();
    state = state.copyWith(busy: true, banner: null);
    try {
      final body = await _request(code, leaveGroupId: leaveGroupId, successorId: successorId);
      final result = await guardApi(() => _api.requestJoin(body));
      if (!ref.mounted) return const JoinDone();
      if (result.alreadyMember) return JoinAlreadyMember(result.id);
      _track('group_join_request', {
        'member_count': preview.memberCount,
        'left_old_group': leaveGroupId != null,
      });
      state = state.copyWith(sent: true);
      return const JoinDone();
    } on AppFailure catch (f) {
      if (!ref.mounted) return const JoinDone();
      // Vừa vào nhóm khác ở máy khác: tải lại để hỏi MSG-14-07 đúng nhóm
      if (f.msgCode == MsgCode.MSG_14_07) {
        state = state.copyWith(busy: false);
        return await find(code);
      }
      return _fail(f);
    } finally {
      if (ref.mounted) state = state.copyWith(busy: false);
    }
  }

  JoinOutcome _fail(AppFailure f) {
    if (f.kind == FailureKind.network) {
      state = state.copyWith(banner: ErrorBanner.network); // E5: MSG-14-08
      return const JoinDone();
    }
    _track('group_join_fail', {'code': f.msgCode});
    switch (f.msgCode) {
      case MsgCode.MSG_14_02 ||
          MsgCode.MSG_14_05 ||
          MsgCode.MSG_14_06 ||
          MsgCode.MSG_14_11 ||
          MsgCode.MSG_14_12 ||
          MsgCode.MSG_16_08: // A4: người được chọn vừa rời nhóm cũ
        final message = msgBody(f.msgCode!, f.params);
        // Chưa có thẻ nhóm: hiện dòng dưới ô (STT 7)
        if (state.preview == null) {
          state = state.copyWith(codeError: message);
          return const JoinDone();
        }
        final title = msgInfo(f.msgCode!).title;
        return JoinAlert(title: title.isEmpty ? 'Chưa gửi được yêu cầu' : title, body: message);
    }
    // Trưởng nhóm cũ chưa chuyển quyền: hiện detail của máy chủ
    final detail = f.clientErrorDetail;
    if (detail != null) return JoinAlert(title: 'Chưa gửi được yêu cầu', body: detail);
    state = state.copyWith(banner: ErrorBanner.forUnhandled(f));
    return const JoinDone();
  }
}
