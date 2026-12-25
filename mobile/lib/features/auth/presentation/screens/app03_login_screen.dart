/// APP-03 Đăng nhập – docs/srs/APP-03.md
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/env/app_env.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/platform/client_platform.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/auth/data/social_sign_in.dart';
import 'package:gotogether/features/auth/domain/login_notice.dart';
import 'package:gotogether/features/auth/presentation/auth_route_args.dart';
import 'package:gotogether/features/auth/presentation/controllers/app03_login_controller.dart';
import 'package:gotogether/features/auth/presentation/widgets/auth_form_scaffold.dart';
import 'package:gotogether/features/auth/presentation/widgets/login_dialogs.dart';
import 'package:gotogether/features/auth/presentation/widgets/login_header.dart';
import 'package:gotogether/features/auth/presentation/widgets/social_login_buttons.dart';
import 'package:gotogether/features/system_status/presentation/controllers/system_overlay_controller.dart';
import 'package:material_ui/material_ui.dart';

class App03LoginScreen extends ConsumerStatefulWidget {
  const App03LoginScreen({super.key, this.args = const App03LoginArgs()});

  final App03LoginArgs args;

  @override
  ConsumerState<App03LoginScreen> createState() => _App03LoginScreenState();
}

class _App03LoginScreenState extends ConsumerState<App03LoginScreen> {
  final _identifier = TextEditingController();
  final _password = TextEditingController();
  final _passwordFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _identifier.text = widget.args.prefillIdentifier ?? '';
    WidgetsBinding.instance.addPostFrameCallback((_) => _onFirstFrame());
  }

  @override
  void dispose() {
    _identifier.dispose();
    _password.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  App03LoginController get _controller => ref.read(app03LoginControllerProvider.notifier);

  Future<void> _onFirstFrame() async {
    if (!mounted) return;
    await _controller.trackView(widget.args.source);
    if (!mounted) return;
    if (widget.args.passwordResetDone) {
      showGtToast(msgBody(MsgCode.MSG_50_03)); // A6
    }
    if (widget.args.accountDeletionRequested) {
      showGtToast(msgBody(MsgCode.MSG_42_05)); // A3 của APP-42
    }
    switch (widget.args.notice) {
      case LoginNotice.sessionExpired:
        // Phiên hết hạn: toast MSG-01-04 tự ẩn sau 3 giây
        showGtToast(msgBody(MsgCode.MSG_01_04), tone: GtTone.warning);
      case LoginNotice.accountLocked:
        // Tài khoản bị khóa: popup MSG-01-05
        await showLoginErrorDialog(context, MsgCode.MSG_01_05);
      case LoginNotice.reconsentRequired:
      case null:
        break;
    }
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
    _controller.trackForgotOpen(source);
    final id = _identifier.text.trim().toLowerCase();
    // A2: ô thứ nhất là email thì điền sẵn sang APP-48
    unawaited(
      context.push(
        Routes.app48ForgotPassword,
        extra: App48Args(
          email: id.contains('@') ? id : null,
          source: source == 'lock_popup'
              ? ForgotPasswordSource.lockPopup
              : ForgotPasswordSource.login,
        ),
      ),
    );
  }

  // AC-07
  Future<void> _openRegister() async {
    _controller.trackRegisterOpen();
    final result = await context.push<App49Result>(Routes.app49Register);
    if (!mounted || result == null) return;
    // APP-49 E5, E12: về APP-03 điền sẵn email; "Quên mật khẩu?" thì mở APP-48 điền sẵn email
    _identifier.text = result.email;
    _password.clear();
    if (result.forgotPassword) {
      unawaited(
        context.push(
          Routes.app48ForgotPassword,
          extra: App48Args(email: result.email, source: ForgotPasswordSource.register),
        ),
      );
    }
  }

  /// Làm theo [LoginEffect] controller trả về; có thể nối tiếp (khôi phục / đồng ý → gửi lại).
  Future<void> _handle(LoginEffect effect) async {
    if (!mounted) return;
    switch (effect) {
      case LoginNoEffect():
        break;
      case LoginNavigate(:final path, :final toastMsgCode):
        if (toastMsgCode != null) showGtToast(msgBody(toastMsgCode)); // A8: MSG-03-14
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
    // E6 / E8: banner chung đầu màn hình (APP-47), đóng được, không khóa app (QĐ-22)
    ref.listenErrorBanner(app03LoginControllerProvider.select((s) => s.banner), onRetry: _retry);
    final busy = state.isBusy;

    return AuthFormScaffold(
      padding: const EdgeInsets.fromLTRB(GtSpace.s5, GtSpace.s8, GtSpace.s5, GtSpace.s5),
      autofill: true,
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
            onPressed: busy ? null : () => _openForgotPassword('link'),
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
          // BR-14: chỉ iOS. Tạm ẩn (phát triển sau) tới khi bật APPLE_SIGN_IN_ENABLED
          showApple:
              ref.watch(clientPlatformProvider) == ClientPlatform.ios &&
              ref.watch(appEnvProvider).appleSignInEnabled,
          inProgress: state.socialInProgress,
          enabled: !busy,
          onPressed: _signInWith,
        ),
        const SizedBox(height: GtSpace.s6),
        // STT 12: bấm cả dòng đều mở APP-49 (AC-07)
        GtTextLink(
          prefix: 'Chưa có tài khoản? ',
          label: 'Đăng ký ngay',
          expand: true,
          onTap: busy ? null : _openRegister,
        ),
      ],
    );
  }
}
