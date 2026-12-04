import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/auth/session_repository.dart';
import 'package:gotogether/core/error/app_failure.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/network/api_guard.dart';
import 'package:gotogether/core/storage/local_prefs_storage.dart';
import 'package:gotogether/features/auth/data/app_attestation.dart';
import 'package:gotogether/features/auth/data/auth_api.dart';
import 'package:gotogether/features/auth/data/login_device_provider.dart';
import 'package:gotogether/features/auth/data/social_sign_in.dart';
import 'package:gotogether/features/auth/domain/login_models.dart';
import 'package:gotogether/features/auth/presentation/auth_route_args.dart';
import 'package:gotogether/features/auth/presentation/controllers/app03_login_analytics.dart';
import 'package:gotogether/features/auth/presentation/controllers/app03_login_effects.dart';
import 'package:gotogether/features/auth/presentation/controllers/app03_login_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

export 'package:gotogether/features/auth/presentation/controllers/app03_login_effects.dart';
export 'package:gotogether/features/auth/presentation/controllers/app03_login_state.dart';

part 'app03_login_controller.g.dart';

/// Điều phối APP-03: gọi API đăng nhập, đổi kết quả / mã lỗi thành state và [LoginEffect].
@riverpod
class App03LoginController extends _$App03LoginController {
  /// Yêu cầu gần nhất, giữ trong bộ nhớ để gọi lại khi khôi phục (A8) / đồng ý (A10) / Thử lại.
  /// Không lưu xuống máy (mục 11: app không tự lưu mật khẩu).
  PasswordLoginRequest? _lastPassword;
  SocialLoginRequest? _lastSocial;

  /// Ngày tài khoản bị xóa hẳn ở MSG-03-12 gần nhất (sự kiện `account_restore`).
  DateTime? _purgeAfter;

  @override
  App03LoginState build() {
    ref.onDispose(() {
      _lastPassword = null;
      _lastSocial = null;
    });
    return const App03LoginState();
  }

  AnalyticsTracker get _analytics => ref.read(analyticsTrackerProvider);

  /// Sự kiện `login_view`: nguồn mở và có link đang chờ hay không.
  Future<void> trackView(LoginSource source) async {
    final pendingLink = await ref.read(localPrefsStorageProvider).readPendingDeepLink();
    _analytics.track('login_view', loginViewParams(source, pendingLink));
  }

  /// Sự kiện `forgot_open` (AC-05): [source] là `link` hoặc `lock_popup`.
  void trackForgotOpen(String source) => _analytics.track('forgot_open', {'source': source});

  /// Sự kiện `register_open` (AC-07).
  void trackRegisterOpen() => _analytics.track('register_open');

  /// AC-01: gõ vào ô thì ẩn dòng báo lỗi của ô đó.
  void clearIdentifierError() {
    if (state.identifierError != null) state = state.copyWith(identifierError: null);
  }

  void clearPasswordError() {
    if (state.passwordError != null) state = state.copyWith(passwordError: null);
  }

  /// AC-04: bấm "Đăng nhập" hoặc phím "Xong".
  Future<LoginEffect> submit(String identifier, String password) async {
    if (state.isBusy) return const LoginNoEffect();
    // BR-03: bỏ khoảng trắng đầu, cuối và đổi chữ thường ô thứ nhất; mật khẩu giữ nguyên
    final id = identifier.trim().toLowerCase();
    final identifierError = id.isEmpty ? msgBody(MsgCode.MSG_03_01) : null;
    final passwordError = password.isEmpty ? msgBody(MsgCode.MSG_03_02) : null;
    if (identifierError != null || passwordError != null) {
      // V-01, V-02, E1: không gửi lên máy chủ
      state = state.copyWith(identifierError: identifierError, passwordError: passwordError);
      return const LoginNoEffect();
    }
    // BR-11: khóa ngay, trước khi đọc thiết bị / mã xác thực, để bấm lặp không gửi 2 lần
    state = state.copyWith(isSubmitting: true, banner: null, passwordError: null);
    try {
      _lastPassword = PasswordLoginRequest(
        identifier: id,
        password: password,
        device: await ref.read(loginDeviceProvider.future),
        attestationToken: await ref.read(appAttestationProvider).token(),
      );
    } on Object {
      if (ref.mounted) state = state.copyWith(isSubmitting: false);
      rethrow;
    }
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
    try {
      _lastSocial = SocialLoginRequest(
        provider: provider,
        idToken: idToken,
        device: await ref.read(loginDeviceProvider.future),
        attestationToken: await ref.read(appAttestationProvider).token(),
      );
    } on Object {
      if (ref.mounted) state = state.copyWith(socialInProgress: null);
      rethrow;
    }
    _lastPassword = null;
    return await _sendSocial(_lastSocial!);
  }

  /// AC-13 / "Để sau" ở MSG-03-12.
  Future<LoginEffect> answerRestore({required bool restore}) async {
    if (state.isBusy) return const LoginNoEffect(); // BR-11
    _analytics.track('account_restore', {
      'choice': restore ? 'restore' : 'later',
      'daysLeft': daysLeftUntil(_purgeAfter),
    });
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
    if (state.isBusy) return const LoginNoEffect(); // BR-11
    final social = _lastSocial;
    if (accepted == null || social == null) {
      _forgetRequests();
      return const LoginNoEffect();
    }
    _analytics.track('consent_accept', {
      'reason': 'new_account',
      'versions': accepted.map((d) => '${d.type.apiValue}:${d.versionNo}').join(','),
    });
    return await _sendSocial(
      social.copyWith(consentDocumentIds: accepted.map((d) => d.id).toList()),
    );
  }

  /// Nút "Thử lại" trên banner mất mạng / lỗi máy chủ.
  Future<LoginEffect> retry() async {
    if (state.isBusy) return const LoginNoEffect(); // BR-11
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
      _analytics.track('login_submit', {'result': loginResultName(res), 'method': method});
      return await _handleResponse(res);
    } on AppFailure catch (f) {
      final effect = _handleFailure(f);
      _analytics.track('login_submit', {'result': loginFailureName(f), 'method': method});
      if (f.msgCode == MsgCode.MSG_03_04) _analytics.track('login_lock');
      return effect;
    } finally {
      if (ref.mounted) state = state.copyWith(isSubmitting: false);
    }
  }

  Future<LoginEffect> _sendSocial(SocialLoginRequest request) async {
    final provider = request.provider;
    state = state.copyWith(socialInProgress: provider, banner: null);
    try {
      final res = await guardApi(() => ref.read(authApiProvider).socialLogin(request));
      if (res.result == LoginResult.success) {
        _trackSocial(
          provider,
          'success',
          newAccount: res.newAccount,
          hiddenEmail: provider == SocialProvider.apple
              ? appleUsesHiddenEmail(request.idToken)
              : null,
        );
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
      case LoginResult.pendingDeletion:
        _purgeAfter = res.purgeAfter;
        return LoginAskRestore(res.purgeAfter);
      case LoginResult.consentRequired:
        return LoginAskConsent(res.consentDocuments);
      case LoginResult.success:
        break;
    }
    final tokens = res.tokens;
    if (tokens == null) {
      // Máy chủ báo thành công nhưng thiếu token: coi như máy chủ lỗi (E8), không lưu phiên
      state = state.copyWith(banner: ErrorBanner.server);
      return const LoginNoEffect();
    }
    // BR-09: lưu phiên trên máy
    await ref
        .read(sessionRepositoryProvider)
        .start(accessToken: tokens.accessToken, refreshToken: tokens.refreshToken);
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
      state = state.copyWith(banner: ErrorBanner.network);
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
    // E8: máy chủ lỗi → banner MSG-47-08 (4xx không có MSG: toast nội dung máy chủ trả)
    state = state.copyWith(banner: ErrorBanner.forUnhandled(f));
    return const LoginNoEffect();
  }

  void _forgetRequests() {
    _lastPassword = null;
    _lastSocial = null;
    _purgeAfter = null;
  }

  void _trackSocial(
    SocialProvider provider,
    String result, {
    bool? newAccount,
    bool? hiddenEmail,
  }) => _analytics.track(
    socialLoginEvent(provider),
    socialLoginParams(result, newAccount: newAccount, hiddenEmail: hiddenEmail),
  );
}
