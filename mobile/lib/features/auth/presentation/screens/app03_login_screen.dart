/// APP-03 Đăng nhập – docs/srs/APP-03.md
library;

import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/storage/local_prefs_storage.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/auth/data/social_sign_in.dart';
import 'package:gotogether/features/auth/domain/login_notice.dart';
import 'package:gotogether/features/auth/presentation/controllers/app03_login_controller.dart';
import 'package:gotogether/features/auth/presentation/screens/app49_register_screen.dart';
import 'package:gotogether/features/auth/presentation/widgets/login_dialogs.dart';
import 'package:gotogether/features/auth/presentation/widgets/login_parts.dart';
import 'package:material_ui/material_ui.dart';

/// Nguồn mở APP-03 (sự kiện `login_view`).
enum LoginSource { launch, onboarding, logout, resetPassword }

/// Tham số khi mở APP-03 (truyền qua `extra` của go_router).
class App03LoginArgs {
  const App03LoginArgs({
    this.source = LoginSource.launch,
    this.notice,
    this.prefillIdentifier,
    this.passwordResetDone = false,
  });

  /// Chấp nhận cả [LoginNotice] lẫn [App03LoginArgs].
  factory App03LoginArgs.from(Object? extra) => switch (extra) {
    final App03LoginArgs args => args,
    final LoginNotice notice => App03LoginArgs(notice: notice),
    _ => const App03LoginArgs(),
  };

  final LoginSource source;

  /// Thông báo khi chuyển về APP-03: MSG-01-04 (toast) / MSG-01-05 (popup).
  final LoginNotice? notice;

  /// Điền sẵn ô thứ nhất (vd quay về từ APP-50).
  final String? prefillIdentifier;

  /// A6: đặt lại mật khẩu xong → toast MSG-50-03.
  final bool passwordResetDone;
}

class App03LoginScreen extends ConsumerStatefulWidget {
  const App03LoginScreen({super.key, this.args = const App03LoginArgs()});

  final App03LoginArgs args;

  @override
  ConsumerState<App03LoginScreen> createState() => _App03LoginScreenState();
}

class _App03LoginScreenState extends ConsumerState<App03LoginScreen> {
  static const _toastDuration = Duration(seconds: 3);

  final _identifier = TextEditingController();
  final _password = TextEditingController();
  final _passwordFocus = FocusNode();

  String? _toast;
  GtTone _toastTone = GtTone.success;
  Timer? _toastTimer;

  @override
  void initState() {
    super.initState();
    _identifier.text = widget.args.prefillIdentifier ?? '';
    WidgetsBinding.instance.addPostFrameCallback((_) => _onFirstFrame());
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    _identifier.dispose();
    _password.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  App03LoginController get _controller => ref.read(app03LoginControllerProvider.notifier);

  Future<void> _onFirstFrame() async {
    if (!mounted) return;
    final pendingLink = await ref.read(localPrefsStorageProvider).readPendingDeepLink();
    ref.read(analyticsTrackerProvider).track('login_view', {
      'source': switch (widget.args.source) {
        LoginSource.launch => 'launch',
        LoginSource.onboarding => 'onboarding',
        LoginSource.logout => 'logout',
        LoginSource.resetPassword => 'reset_password',
      },
      'hasPendingLink': pendingLink != null && pendingLink.isNotEmpty,
    });
    if (!mounted) return;
    if (widget.args.passwordResetDone) {
      _showToast(msgCatalog[MsgCode.MSG_50_03]!.body); // A6
    }
    switch (widget.args.notice) {
      case LoginNotice.sessionExpired:
        // Phiên hết hạn: toast MSG-01-04 tự ẩn sau 3 giây
        _showToast(msgCatalog[MsgCode.MSG_01_04]!.body, tone: GtTone.warning);
      case LoginNotice.accountLocked:
        // Tài khoản bị khóa: popup MSG-01-05
        await showLoginErrorDialog(context, MsgCode.MSG_01_05);
      case LoginNotice.reconsentRequired:
      case null:
        break;
    }
  }

  void _showToast(String message, {GtTone tone = GtTone.success}) {
    _toastTimer?.cancel();
    setState(() {
      _toast = message;
      _toastTone = tone;
    });
    _toastTimer = Timer(_toastDuration, () {
      if (mounted) setState(() => _toast = null);
    });
  }

  // AC-04
  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    await _handle(await _controller.submit(_identifier.text, _password.text));
  }

  // AC-06, AC-11
  Future<void> _signInWith(SocialProvider provider) async {
    FocusScope.of(context).unfocus();
    await _handle(await _controller.signInWith(provider));
  }

  Future<void> _retry() async {
    await _handle(await _controller.retry());
  }

  // AC-05
  void _openForgotPassword(String source) {
    ref.read(analyticsTrackerProvider).track('forgot_open', {'source': source});
    final id = _identifier.text.trim().toLowerCase();
    // A2: ô thứ nhất là email thì điền sẵn sang APP-48
    unawaited(context.push(Routes.app48ForgotPassword, extra: id.contains('@') ? id : null));
  }

  // AC-07
  Future<void> _openRegister() async {
    ref.read(analyticsTrackerProvider).track('register_open');
    final result = await context.push<App49Result>(Routes.app49Register);
    if (!mounted || result == null) return;
    // APP-49 E5, E12: về APP-03 điền sẵn email; "Quên mật khẩu?" thì mở APP-48 điền sẵn email
    _identifier.text = result.email;
    _password.clear();
    if (result.forgotPassword) {
      unawaited(context.push(Routes.app48ForgotPassword, extra: result.email));
    }
  }

  /// Làm theo [LoginEffect] controller trả về; có thể nối tiếp (khôi phục / đồng ý → gửi lại).
  Future<void> _handle(LoginEffect effect) async {
    if (!mounted) return;
    switch (effect) {
      case LoginNoEffect(:final clearPassword):
        if (clearPassword) _password.clear(); // E2
      case LoginNavigate(:final path):
        // TODO(KAN-24): MSG-03-14 (toastMsgCode) hiện ở màn hình đích khi có toast toàn cục
        context.go(path);
      case LoginShowDialog(:final msgCode, :final params, :final provider):
        if (msgCode == MsgCode.MSG_03_04) {
          final forgot = await showPasswordLockedDialog(context, params);
          if (forgot && mounted) _openForgotPassword('lock_popup');
        } else {
          await showLoginErrorDialog(context, msgCode, provider: provider);
        }
      case LoginAskRestore(:final purgeAfter):
        final restore = await showRestoreAccountDialog(context, purgeAfter);
        if (!mounted) return;
        await _handle(await _controller.answerRestore(restore: restore));
      case LoginAskConsent(:final documents):
        final accepted = await showConsentSheet(context, documents);
        if (!mounted) return;
        await _handle(await _controller.answerConsent(accepted));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(app03LoginControllerProvider);
    final c = context.gt;
    final busy = state.isBusy;

    return Scaffold(
      backgroundColor: c.surfacePage,
      body: GestureDetector(
        // AC-09: bấm ra ngoài ô nhập thì ẩn bàn phím
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusScope.of(context).unfocus(),
        child: SafeArea(
          child: Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(GtSpace.s5, GtSpace.s8, GtSpace.s5, GtSpace.s5),
                child: AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const LoginHeader(),
                      const SizedBox(height: GtSpace.s6),
                      GtTextField(
                        label: 'Tên đăng nhập hoặc Email',
                        controller: _identifier,
                        placeholder: 'minhanh_hn hoặc ban@gmail.com',
                        errorText: state.identifierError,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.username, AutofillHints.email],
                        maxLength: 100, // QĐ-73
                        clearable: true,
                        autocorrect: false,
                        enabled: !busy,
                        onChanged: (_) => _controller.clearIdentifierError(),
                        onSubmitted: (_) => _passwordFocus.requestFocus(),
                      ),
                      const SizedBox(height: GtSpace.s4),
                      GtTextField(
                        label: 'Mật khẩu',
                        controller: _password,
                        focusNode: _passwordFocus,
                        placeholder: 'Nhập mật khẩu',
                        errorText: state.passwordError,
                        isPassword: true,
                        textInputAction: TextInputAction.done,
                        autofillHints: const [AutofillHints.password],
                        maxLength: 20, // QĐ-70
                        enabled: !busy,
                        onChanged: (_) => _controller.clearPasswordError(),
                        onSubmitted: (_) => _submit(),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: GtButton.ghost(
                          label: 'Quên mật khẩu?',
                          onPressed: () => _openForgotPassword('link'),
                        ),
                      ),
                      const SizedBox(height: GtSpace.s2),
                      GtButton(
                        label: 'Đăng nhập',
                        isLoading: state.isSubmitting,
                        // BR-11: khóa bấm lặp khi đang xử lý
                        onPressed: busy ? null : _submit,
                      ),
                      const SizedBox(height: GtSpace.s5),
                      const LoginOrDivider(),
                      const SizedBox(height: GtSpace.s5),
                      SocialLoginButtons(
                        showApple: Platform.isIOS, // BR-14
                        inProgress: state.socialInProgress,
                        enabled: !busy,
                        onPressed: _signInWith,
                      ),
                      const SizedBox(height: GtSpace.s6),
                      RegisterLink(onTap: _openRegister),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: GtSpace.s2,
                left: GtSpace.s4,
                right: GtSpace.s4,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (state.banner == LoginBanner.network)
                      _errorBanner(MsgCode.MSG_47_01)
                    else if (state.banner == LoginBanner.server)
                      _errorBanner(MsgCode.MSG_47_08),
                    if (_toast != null)
                      Padding(
                        padding: const EdgeInsets.only(top: GtSpace.s2),
                        child: LoginTopToast(message: _toast!, tone: _toastTone),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// E6 / E8: banner đầu màn hình, đóng được, không khóa app (QĐ-22).
  Widget _errorBanner(String msgCode) {
    final msg = msgCatalog[msgCode]!;
    return GtNetworkBanner(
      title: msg.title,
      message: msg.body,
      onRetry: _retry,
      onDismiss: _controller.dismissBanner,
    );
  }
}
