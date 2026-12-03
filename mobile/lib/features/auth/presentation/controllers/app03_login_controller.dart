import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/error/app_failure.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/network/api_guard.dart';
import 'package:gotogether/core/storage/local_prefs_storage.dart';
import 'package:gotogether/core/storage/token_storage.dart';
import 'package:gotogether/features/auth/data/app_attestation.dart';
import 'package:gotogether/features/auth/data/auth_api.dart';
import 'package:gotogether/features/auth/data/login_device_provider.dart';
import 'package:gotogether/features/auth/data/social_sign_in.dart';
import 'package:gotogether/features/auth/domain/login_models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app03_login_controller.freezed.dart';
part 'app03_login_controller.g.dart';

/// Banner đầu màn hình APP-03: mất mạng (MSG-47-01, E6) hoặc máy chủ lỗi (MSG-47-08, E8).
enum LoginBanner { network, server }

@freezed
abstract class App03LoginState with _$App03LoginState {
  const factory App03LoginState({
    /// Dòng báo lỗi dưới ô thứ nhất (MSG-03-01).
    String? identifierError,

    /// Dòng báo lỗi dưới ô mật khẩu (MSG-03-02, 03, 05, 10).
    String? passwordError,

    /// Đang gửi đăng nhập bằng mật khẩu (BR-11).
    @Default(false) bool isSubmitting,

    /// Đang đăng nhập Google / Apple (BR-11).
    SocialProvider? socialInProgress,
    LoginBanner? banner,
  }) = _App03LoginState;

  const App03LoginState._();

  bool get isBusy => isSubmitting || socialInProgress != null;
}

/// Việc màn hình phải làm sau một lần gọi controller (hộp thoại, chuyển màn hình).
sealed class LoginEffect {
  const LoginEffect();
}

/// Không cần làm gì thêm (lỗi đã hiện trong state, hoặc người dùng hủy).
class LoginNoEffect extends LoginEffect {
  const LoginNoEffect({this.clearPassword = false});

  /// E2: xóa trống ô mật khẩu sau khi sai thông tin.
  final bool clearPassword;
}

/// Đăng nhập xong: chuyển màn hình theo BR-08, kèm toast (MSG-03-14) nếu có.
class LoginNavigate extends LoginEffect {
  const LoginNavigate(this.path, {this.toastMsgCode});

  final String path;
  final String? toastMsgCode;
}

/// Popup MSG-01-05, MSG-03-04, MSG-03-07, MSG-03-11.
class LoginShowDialog extends LoginEffect {
  const LoginShowDialog(this.msgCode, {this.params = const {}, this.provider});

  final String msgCode;
  final Map<String, dynamic> params;

  /// MSG-03-07 của Apple đổi chữ "Google" thành "Apple" (A9 bước 4).
  final SocialProvider? provider;
}

/// A8: hỏi khôi phục tài khoản đang chờ xóa (MSG-03-12).
class LoginAskRestore extends LoginEffect {
  const LoginAskRestore(this.purgeAfter);

  final DateTime? purgeAfter;
}

/// A10: bảng đồng ý điều khoản khi tạo tài khoản qua Google / Apple (MSG-03-13).
class LoginAskConsent extends LoginEffect {
  const LoginAskConsent(this.documents);

  final List<ConsentDocument> documents;
}

/// Điều phối APP-03: gọi API đăng nhập, đổi kết quả / mã lỗi thành state và [LoginEffect].
@riverpod
class App03LoginController extends _$App03LoginController {
  /// Yêu cầu gần nhất, giữ trong bộ nhớ để gọi lại khi khôi phục (A8) / đồng ý (A10) / Thử lại.
  /// Không lưu xuống máy (mục 11: app không tự lưu mật khẩu).
  PasswordLoginRequest? _lastPassword;
  SocialLoginRequest? _lastSocial;

  @override
  App03LoginState build() {
    ref.onDispose(() {
      _lastPassword = null;
      _lastSocial = null;
    });
    return const App03LoginState();
  }

  AnalyticsTracker get _analytics => ref.read(analyticsTrackerProvider);

  /// AC-01: gõ vào ô thì ẩn dòng báo lỗi của ô đó.
  void clearIdentifierError() {
    if (state.identifierError != null) state = state.copyWith(identifierError: null);
  }

  void clearPasswordError() {
    if (state.passwordError != null) state = state.copyWith(passwordError: null);
  }

  void dismissBanner() => state = state.copyWith(banner: null);

  /// AC-04: bấm "Đăng nhập" hoặc phím "Xong".
  Future<LoginEffect> submit(String identifier, String password) async {
    if (state.isBusy) return const LoginNoEffect();
    // BR-03: bỏ khoảng trắng đầu, cuối và đổi chữ thường ô thứ nhất; mật khẩu giữ nguyên
    final id = identifier.trim().toLowerCase();
    final identifierError = id.isEmpty ? msgCatalog[MsgCode.MSG_03_01]!.body : null;
    final passwordError = password.isEmpty ? msgCatalog[MsgCode.MSG_03_02]!.body : null;
    if (identifierError != null || passwordError != null) {
      // V-01, V-02, E1: không gửi lên máy chủ
      state = state.copyWith(identifierError: identifierError, passwordError: passwordError);
      return const LoginNoEffect();
    }
    _lastPassword = PasswordLoginRequest(
      identifier: id,
      password: password,
      device: await ref.read(loginDeviceProvider.future),
      attestationToken: await ref.read(appAttestationProvider).token(),
    );
    _lastSocial = null;
    return await _sendPassword(_lastPassword!);
  }

  /// AC-06, AC-11: bấm "Google" / "Apple".
  Future<LoginEffect> signInWith(SocialProvider provider) async {
    if (state.isBusy) return const LoginNoEffect();
    state = state.copyWith(socialInProgress: provider, banner: null);
    final String? idToken;
    try {
      idToken = await ref.read(socialSignInProvider).signIn(provider);
    } on SocialSignInException {
      state = state.copyWith(socialInProgress: null);
      _trackSocial(provider, 'error');
      return LoginShowDialog(MsgCode.MSG_03_07, provider: provider);
    }
    if (idToken == null) {
      // A1 bước 6: đóng hộp chọn tài khoản thì ở lại, không báo lỗi
      state = state.copyWith(socialInProgress: null);
      _trackSocial(provider, 'cancel');
      return const LoginNoEffect();
    }
    _lastSocial = SocialLoginRequest(
      provider: provider.apiValue,
      idToken: idToken,
      device: await ref.read(loginDeviceProvider.future),
      attestationToken: await ref.read(appAttestationProvider).token(),
    );
    _lastPassword = null;
    return await _sendSocial(_lastSocial!);
  }

  /// AC-13 / "Để sau" ở MSG-03-12.
  Future<LoginEffect> answerRestore({required bool restore}) async {
    _analytics.track('account_restore', {'choice': restore ? 'restore' : 'later'});
    if (!restore) {
      _forgetRequests();
      return const LoginNoEffect();
    }
    final password = _lastPassword;
    if (password != null) return await _sendPassword(password.copyWith(restoreAccount: true));
    final social = _lastSocial;
    if (social != null) return await _sendSocial(social.copyWith(restoreAccount: true));
    return const LoginNoEffect();
  }

  /// AC-12: "Đồng ý và tiếp tục" ở bảng đồng ý; `null` khi người dùng đóng bảng (không tạo tài khoản).
  Future<LoginEffect> answerConsent(List<ConsentDocument>? accepted) async {
    final social = _lastSocial;
    if (accepted == null || social == null) {
      _forgetRequests();
      return const LoginNoEffect();
    }
    _analytics.track('consent_accept', {
      'reason': 'new_account',
      'versions': accepted.map((d) => '${d.type}:${d.versionNo}').join(','),
    });
    return await _sendSocial(
      social.copyWith(consentDocumentIds: accepted.map((d) => d.id).toList()),
    );
  }

  /// Nút "Thử lại" trên banner mất mạng / lỗi máy chủ.
  Future<LoginEffect> retry() async {
    final password = _lastPassword;
    if (password != null) return await _sendPassword(password);
    final social = _lastSocial;
    if (social != null) return await _sendSocial(social);
    state = state.copyWith(banner: null);
    return const LoginNoEffect();
  }

  Future<LoginEffect> _sendPassword(PasswordLoginRequest request) async {
    state = state.copyWith(isSubmitting: true, banner: null, passwordError: null);
    final method = request.identifier.contains('@') ? 'email' : 'username';
    try {
      final res = await guardApi(() => ref.read(authApiProvider).login(request));
      _analytics.track('login_submit', {'result': _resultName(res), 'method': method});
      return await _handleResponse(res);
    } on AppFailure catch (f) {
      final effect = _handleFailure(f);
      _analytics.track('login_submit', {'result': _failureName(f), 'method': method});
      if (f.msgCode == MsgCode.MSG_03_04) _analytics.track('login_lock');
      return effect;
    } finally {
      if (ref.mounted) state = state.copyWith(isSubmitting: false);
    }
  }

  Future<LoginEffect> _sendSocial(SocialLoginRequest request) async {
    final provider = SocialProvider.values.firstWhere((p) => p.apiValue == request.provider);
    state = state.copyWith(socialInProgress: provider, banner: null);
    try {
      final res = await guardApi(() => ref.read(authApiProvider).socialLogin(request));
      if (res.result == LoginResponse.success) {
        _trackSocial(provider, 'success', newAccount: res.newAccount);
      }
      return await _handleResponse(res);
    } on AppFailure catch (f) {
      _trackSocial(provider, 'error');
      return _handleFailure(f, provider: provider);
    } finally {
      if (ref.mounted) state = state.copyWith(socialInProgress: null);
    }
  }

  Future<LoginEffect> _handleResponse(LoginResponse res) async {
    switch (res.result) {
      case LoginResponse.pendingDeletion:
        return LoginAskRestore(res.purgeAfter);
      case LoginResponse.consentRequired:
        return LoginAskConsent(res.consentDocuments);
    }
    final tokens = res.tokens!;
    // BR-09: lưu phiên trên máy
    await ref
        .read(tokenStorageProvider)
        .save(access: tokens.accessToken, refresh: tokens.refreshToken);
    _forgetRequests();
    return LoginNavigate(
      await _nextPath(profileCompleted: res.profileCompleted),
      toastMsgCode: res.restored ? MsgCode.MSG_03_14 : null,
    );
  }

  /// BR-08: hồ sơ chưa xong → APP-05; có link đang chờ → màn hình của link; còn lại → APP-07.
  /// A7: hồ sơ chưa xong thì giữ link để mở sau khi tạo hồ sơ.
  Future<String> _nextPath({required bool profileCompleted}) async {
    if (!profileCompleted) return Routes.app05ProfileSetup;
    final link = await ref.read(localPrefsStorageProvider).consumePendingDeepLink();
    return link != null && link.isNotEmpty ? link : Routes.app07Home;
  }

  LoginEffect _handleFailure(AppFailure f, {SocialProvider? provider}) {
    if (f.kind == FailureKind.network) {
      // E6, V-08: banner MSG-47-01, giữ nội dung đã nhập
      state = state.copyWith(banner: LoginBanner.network);
      return const LoginNoEffect();
    }
    switch (f.msgCode) {
      case MsgCode.MSG_03_01:
        state = state.copyWith(identifierError: f.message);
        return const LoginNoEffect();
      case MsgCode.MSG_03_02:
      case MsgCode.MSG_03_10:
        state = state.copyWith(passwordError: f.message);
        return const LoginNoEffect();
      case MsgCode.MSG_03_03:
      case MsgCode.MSG_03_05:
        // E2: báo dưới ô mật khẩu, xóa trống ô mật khẩu, giữ ô thứ nhất
        state = state.copyWith(passwordError: f.message);
        return const LoginNoEffect(clearPassword: true);
      case MsgCode.MSG_03_04:
        return LoginShowDialog(MsgCode.MSG_03_04, params: f.params);
      case MsgCode.MSG_01_05:
      case MsgCode.MSG_03_11:
        _forgetRequests();
        return LoginShowDialog(f.msgCode!);
      case MsgCode.MSG_03_07:
        return LoginShowDialog(MsgCode.MSG_03_07, provider: provider ?? SocialProvider.google);
    }
    // E8: máy chủ lỗi → banner MSG-47-08
    state = state.copyWith(banner: LoginBanner.server);
    return const LoginNoEffect();
  }

  void _forgetRequests() {
    _lastPassword = null;
    _lastSocial = null;
  }

  void _trackSocial(SocialProvider provider, String result, {bool? newAccount}) {
    final params = <String, Object?>{'result': result};
    if (newAccount != null) params['newAccount'] = newAccount;
    _analytics.track(provider == SocialProvider.google ? 'login_google' : 'login_apple', params);
  }

  static String _resultName(LoginResponse res) => switch (res.result) {
    LoginResponse.pendingDeletion => 'pending_deletion',
    _ => 'success',
  };

  static String _failureName(AppFailure f) {
    if (f.kind == FailureKind.network) return 'network_error';
    return switch (f.msgCode) {
      MsgCode.MSG_03_04 => 'password_locked',
      MsgCode.MSG_01_05 => 'account_locked',
      MsgCode.MSG_03_11 => 'device_rejected',
      MsgCode.MSG_03_10 => 'throttled',
      MsgCode.MSG_03_03 || MsgCode.MSG_03_05 => 'wrong_credentials',
      _ => 'server_error',
    };
  }
}
