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

@freezed
abstract class App52State with _$App52State {
  const factory App52State({
    /// Dòng báo lỗi dưới ô Tên đăng nhập (MSG-52-01 tới MSG-52-04).
    String? usernameError,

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

/// Điều phối APP-52: kiểm tra định dạng trên máy (V-01 tới V-05), gọi API hoàn tất đăng ký (mọi
/// kiểm tra cần máy chủ như tên trùng, tên dành riêng chỉ làm khi bấm nút này), đổi mã lỗi thành state và [CredentialsEffect]. Mật khẩu không nằm trong state (BR-08).
@riverpod
class App52RegisterCredentialsController extends _$App52RegisterCredentialsController {
  @override
  App52State build() {
    return const App52State();
  }

  AnalyticsTracker get _analytics => ref.read(analyticsTrackerProvider);

  /// Mở màn hình (sự kiện `register_cred_view`).
  void trackView() => _analytics.track('register_cred_view');

  /// AC-01: gõ hoặc dán vào ô Tên đăng nhập thì ẩn dòng báo lỗi và tên gợi ý.
  /// [pasteRejected]: chuỗi dán có ký tự không hợp lệ đã bị loại bỏ (E2, MSG-52-02).
  void onUsernameChanged(String username, {bool pasteRejected = false}) {
    state = state.copyWith(
      usernameError: pasteRejected ? msgCatalog[MsgCode.MSG_52_02]!.body : null,
      suggestions: const [],
    );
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

  /// AC-06: bấm tên gợi ý. Trả tên để màn hình điền vào ô; lỗi và gợi ý tự ẩn (A1).
  String pickSuggestion(String name) {
    _analytics.track('register_username_taken', {'suggestionSelected': true});
    onUsernameChanged(name);
    return name;
  }

  /// Lỗi liên quan tới tên đăng nhập do máy chủ trả khi bấm "Hoàn tất đăng ký" (V-03).
  /// Trả `true` nếu mã lỗi thuộc ô Tên đăng nhập.
  bool _applyUsernameFailure(AppFailure f) {
    switch (f.msgCode) {
      case MsgCode.MSG_52_01:
      case MsgCode.MSG_52_02:
      case MsgCode.MSG_52_04:
        state = state.copyWith(usernameError: f.message, suggestions: const []);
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
        state = state.copyWith(usernameError: message, suggestions: suggestions);
        _analytics.track('register_username_taken', {'suggestionSelected': false});
        return true;
    }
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
    if (_applyUsernameFailure(f)) {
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
