import 'dart:async';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/error/app_failure.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/network/api_guard.dart';
import 'package:gotogether/core/storage/token_storage.dart';
import 'package:gotogether/features/auth/data/auth_api.dart';
import 'package:gotogether/features/auth/data/login_device_provider.dart';
import 'package:gotogether/features/auth/domain/credential_rules.dart';
import 'package:gotogether/features/auth/domain/register_models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app52_register_credentials_controller.freezed.dart';
part 'app52_register_credentials_controller.g.dart';

/// Banner đầu màn hình APP-52 (E9): mất mạng (MSG-47-01) hoặc máy chủ lỗi (MSG-47-08).
enum CredentialsBanner { network, server }

/// Ô nhập của APP-52, theo thứ tự trên màn hình (để cuộn / focus tới ô lỗi đầu tiên, bước 5).
enum CredentialsField { username, password, confirm }

/// Trạng thái kiểm tra tên đăng nhập (AC-02).
enum UsernameCheckStatus { idle, checking, available }

@freezed
abstract class App52State with _$App52State {
  const factory App52State({
    @Default(UsernameCheckStatus.idle) UsernameCheckStatus usernameStatus,

    /// Dòng báo lỗi dưới ô Tên đăng nhập (MSG-52-01 tới MSG-52-04).
    String? usernameError,

    /// Dòng chữ xám dưới ô Tên đăng nhập khi vượt giới hạn kiểm tra (MSG-52-07, E6).
    String? usernameNotice,

    /// Tên gợi ý còn trống kèm MSG-52-03 (A1).
    @Default(<String>[]) List<String> suggestions,
    String? passwordError,
    String? confirmError,

    /// Điều kiện mật khẩu đang đạt (BR-04, AC-03).
    @Default(PasswordRules()) PasswordRules rules,

    /// Đang gửi "Hoàn tất đăng ký" (BR-09).
    @Default(false) bool isSubmitting,
    CredentialsBanner? banner,
  }) = _App52State;
}

/// Việc màn hình phải làm sau khi bấm "Hoàn tất đăng ký".
sealed class CredentialsEffect {
  const CredentialsEffect();
}

/// Không cần làm gì thêm (đã chặn lặp, hoặc lỗi đã hiện dưới banner).
class CredentialsNoEffect extends CredentialsEffect {
  const CredentialsNoEffect();
}

/// Có ô báo lỗi: cuộn tới và đưa con trỏ vào ô lỗi đầu tiên (luồng chính bước 5).
class CredentialsFieldError extends CredentialsEffect {
  const CredentialsFieldError(this.field);

  final CredentialsField field;
}

/// Tạo tài khoản xong: sang [path] (APP-05) kèm toast [toastMsgCode] (MSG-52-08).
class CredentialsRegistered extends CredentialsEffect {
  const CredentialsRegistered(this.path, {required this.toastMsgCode});

  final String path;
  final String toastMsgCode;
}

/// Popup MSG-52-09 (E7): phiên đăng ký hết hạn.
class CredentialsSessionExpired extends CredentialsEffect {
  const CredentialsSessionExpired();
}

/// Popup MSG-49-06 (E8): email vừa được dùng cho tài khoản khác.
class CredentialsEmailExists extends CredentialsEffect {
  const CredentialsEmailExists();
}

/// Điều phối APP-52: kiểm tra trên máy (V-01 tới V-05), báo sớm tên đăng nhập, gọi API hoàn tất
/// đăng ký, đổi mã lỗi thành state và [CredentialsEffect]. Mật khẩu không nằm trong state (BR-08).
@riverpod
class App52RegisterCredentialsController extends _$App52RegisterCredentialsController {
  /// Ngừng gõ chừng này thì kiểm tra tên (AC-02, BR-06).
  static const _debounce = Duration(milliseconds: 500);

  Timer? _timer;

  /// Số thứ tự lần kiểm tra mới nhất: kết quả của lần cũ bị bỏ qua.
  int _checkSeq = 0;

  @override
  App52State build() {
    ref.onDispose(() => _timer?.cancel());
    return const App52State();
  }

  AnalyticsTracker get _analytics => ref.read(analyticsTrackerProvider);

  /// Mở màn hình (sự kiện `register_cred_view`).
  void trackView() => _analytics.track('register_cred_view');

  /// AC-01: gõ hoặc dán vào ô Tên đăng nhập thì ẩn dòng báo lỗi, hẹn kiểm tra sau 0,5 giây (AC-02).
  /// [pasteRejected]: chuỗi dán có ký tự không hợp lệ đã bị loại bỏ (E2, MSG-52-02).
  void onUsernameChanged(String username, {bool pasteRejected = false}) {
    _timer?.cancel();
    _checkSeq++;
    state = state.copyWith(
      usernameStatus: UsernameCheckStatus.idle,
      usernameError: pasteRejected ? msgCatalog[MsgCode.MSG_52_02]!.body : null,
      usernameNotice: null,
      suggestions: const [],
    );
    if (username.isNotEmpty && !pasteRejected) {
      _timer = Timer(_debounce, () => unawaited(_check(username)));
    }
  }

  /// AC-02: rời ô Tên đăng nhập khi ô có nội dung thì kiểm tra ngay.
  void onUsernameBlur(String username) {
    if (username.isEmpty || state.usernameError != null) return;
    if (state.usernameStatus != UsernameCheckStatus.idle || state.usernameNotice != null) return;
    _timer?.cancel();
    unawaited(_check(username));
  }

  /// AC-03: gõ vào ô Mật khẩu thì cập nhật danh sách điều kiện và ẩn dòng báo lỗi.
  void onPasswordChanged(String password) {
    state = state.copyWith(rules: PasswordRules.of(password), passwordError: null);
  }

  /// Gõ vào ô Xác nhận mật khẩu thì ẩn dòng báo lỗi (mục 6 STT 7).
  void onConfirmChanged() {
    if (state.confirmError != null) state = state.copyWith(confirmError: null);
  }

  void dismissBanner() => state = state.copyWith(banner: null);

  /// AC-06: bấm tên gợi ý. Trả tên để màn hình điền vào ô; kiểm tra lại tên đó ngay.
  String pickSuggestion(String name) {
    _analytics.track('register_username_taken', {'suggestionSelected': true});
    onUsernameChanged(name);
    _timer?.cancel();
    unawaited(_check(name));
    return name;
  }

  Future<void> _check(String username) async {
    // V-02: sai định dạng thì báo luôn, không hỏi máy chủ
    if (!isValidUsername(username)) {
      state = state.copyWith(usernameError: msgCatalog[MsgCode.MSG_52_02]!.body);
      return;
    }
    final seq = ++_checkSeq;
    state = state.copyWith(usernameStatus: UsernameCheckStatus.checking);
    try {
      final request = CheckUsernameRequest(
        username: username,
        device: await ref.read(loginDeviceProvider.future),
      );
      await guardApi(() => ref.read(authApiProvider).checkUsername(request));
      if (!ref.mounted || seq != _checkSeq) return;
      state = state.copyWith(usernameStatus: UsernameCheckStatus.available);
    } on AppFailure catch (f) {
      if (!ref.mounted || seq != _checkSeq) return;
      _applyUsernameFailure(f, early: true);
    }
  }

  /// Lỗi liên quan tới tên đăng nhập từ máy chủ. [early]: báo sớm khi rời ô, các lỗi mạng / máy chủ
  /// bỏ qua vì máy chủ vẫn kiểm tra khi bấm "Hoàn tất đăng ký" (BR-06).
  /// Trả `true` nếu mã lỗi thuộc ô Tên đăng nhập.
  bool _applyUsernameFailure(AppFailure f, {required bool early}) {
    switch (f.msgCode) {
      case MsgCode.MSG_52_01:
      case MsgCode.MSG_52_02:
      case MsgCode.MSG_52_04:
        state = state.copyWith(
          usernameStatus: UsernameCheckStatus.idle,
          usernameError: f.message,
          suggestions: const [],
        );
        return true;
      case MsgCode.MSG_52_03:
        final suggestions = [
          for (final key in const ['gợi ý 1', 'gợi ý 2'])
            if ('${f.params[key] ?? ''}'.isNotEmpty) '${f.params[key]}',
        ];
        // Va chạm tức thời không kịp gợi ý: bỏ cụm "Thử: …" khỏi nội dung
        final message = suggestions.isEmpty
            ? msgCatalog[MsgCode.MSG_52_03]!.body.split(' Thử:').first
            : fillMsgParams(msgCatalog[MsgCode.MSG_52_03]!.body, f.params);
        state = state.copyWith(
          usernameStatus: UsernameCheckStatus.idle,
          usernameError: message,
          suggestions: suggestions,
        );
        _analytics.track('register_username_taken', {'suggestionSelected': false});
        return true;
      case MsgCode.MSG_52_07:
        // E6: dòng chữ xám, không chặn đăng ký
        state = state.copyWith(
          usernameStatus: UsernameCheckStatus.idle,
          usernameNotice: msgCatalog[MsgCode.MSG_52_07]!.body,
        );
        return true;
    }
    if (early) state = state.copyWith(usernameStatus: UsernameCheckStatus.idle);
    return false;
  }

  /// AC-05, AC-08: bấm "Hoàn tất đăng ký" (hoặc phím "Tiếp" ở ô cuối).
  Future<CredentialsEffect> submit({
    required String verificationToken,
    required String username,
    required String password,
    required String confirm,
  }) async {
    if (state.isSubmitting) return const CredentialsNoEffect(); // BR-09
    _timer?.cancel();
    _checkSeq++;

    // V-01 tới V-05, E1, E2, E4, E5: kiểm tra trên máy, không gửi lên máy chủ khi còn lỗi
    final usernameError = username.isEmpty
        ? _missing('tên đăng nhập')
        : (!isValidUsername(username)
              ? msgCatalog[MsgCode.MSG_52_02]!.body
              // Tên đã được báo trùng / dành riêng và chưa sửa: giữ nguyên lỗi
              : state.usernameError);
    final passwordError = password.isEmpty
        ? _missing('mật khẩu')
        : (PasswordRules.of(password).isValid ? null : msgCatalog[MsgCode.MSG_52_05]!.body);
    final confirmError = confirm.isEmpty
        ? _missing('xác nhận mật khẩu')
        : (confirm == password ? null : msgCatalog[MsgCode.MSG_52_06]!.body);
    final first = usernameError != null
        ? CredentialsField.username
        : passwordError != null
        ? CredentialsField.password
        : confirmError != null
        ? CredentialsField.confirm
        : null;
    if (first != null) {
      state = state.copyWith(
        usernameStatus: usernameError == null ? state.usernameStatus : UsernameCheckStatus.idle,
        usernameError: usernameError,
        passwordError: passwordError,
        confirmError: confirmError,
      );
      _trackComplete('validation_error');
      return CredentialsFieldError(first);
    }

    state = state.copyWith(isSubmitting: true, banner: null);
    try {
      final request = CompleteRegisterRequest(
        verificationToken: verificationToken,
        username: username,
        password: password,
        device: await ref.read(loginDeviceProvider.future),
      );
      final res = await guardApi(() => ref.read(authApiProvider).completeRegister(request));
      final tokens = res.tokens!;
      // Luồng chính bước 7: lưu phiên trên máy (mục 11)
      await ref
          .read(tokenStorageProvider)
          .save(access: tokens.accessToken, refresh: tokens.refreshToken);
      _trackComplete('success');
      // Tài khoản mới chưa có hồ sơ → APP-05; link đang chờ mở được giữ tới sau APP-05 (A3)
      return const CredentialsRegistered(Routes.app05ProfileSetup, toastMsgCode: MsgCode.MSG_52_08);
    } on AppFailure catch (f) {
      return _handleSubmitFailure(f);
    } finally {
      if (ref.mounted) state = state.copyWith(isSubmitting: false);
    }
  }

  CredentialsEffect _handleSubmitFailure(AppFailure f) {
    if (f.kind == FailureKind.network) {
      // E9, V-09: banner, giữ nguyên nội dung đã nhập
      state = state.copyWith(banner: CredentialsBanner.network);
      _trackComplete('network_error');
      return const CredentialsNoEffect();
    }
    switch (f.msgCode) {
      case MsgCode.MSG_52_09:
        _trackComplete('session_expired');
        return const CredentialsSessionExpired();
      case MsgCode.MSG_49_06:
        _trackComplete('email_exists');
        return const CredentialsEmailExists();
      case MsgCode.MSG_52_05:
        state = state.copyWith(passwordError: f.message);
        _trackComplete('validation_error');
        return const CredentialsFieldError(CredentialsField.password);
    }
    if (_applyUsernameFailure(f, early: false)) {
      _trackComplete('validation_error');
      return const CredentialsFieldError(CredentialsField.username);
    }
    // E9: máy chủ lỗi → banner MSG-47-08
    state = state.copyWith(banner: CredentialsBanner.server);
    _trackComplete('server_error');
    return const CredentialsNoEffect();
  }

  /// A2: người dùng chọn "Thoát" ở MSG-52-10 thì hủy phiên đăng ký. Không chờ kết quả: phiên vẫn tự
  /// hết hạn sau 30 phút nếu việc hủy không tới được máy chủ.
  void cancelSession(String verificationToken) {
    unawaited(
      guardApi(
        () => ref
            .read(authApiProvider)
            .cancelRegister(CancelRegisterRequest(verificationToken: verificationToken)),
      ).then((_) {}, onError: (_) {}),
    );
  }

  /// MSG-52-01 với chỗ trống là tên ô.
  static String _missing(String field) => fillMsgParams(msgCatalog[MsgCode.MSG_52_01]!.body, {
    'tên đăng nhập / mật khẩu / xác nhận mật khẩu': field,
  });

  /// Sự kiện `register_complete` (mục 13).
  void _trackComplete(String result) => _analytics.track('register_complete', {'result': result});
}
