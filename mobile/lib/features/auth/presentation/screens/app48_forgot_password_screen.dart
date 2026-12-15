/// APP-48 Quên mật khẩu – docs/srs/APP-48.md
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/auth/domain/email_format.dart';
import 'package:gotogether/features/auth/domain/otp_models.dart';
import 'package:gotogether/features/auth/presentation/auth_route_args.dart';
import 'package:gotogether/features/auth/presentation/controllers/app48_forgot_password_controller.dart';
import 'package:gotogether/features/auth/presentation/widgets/auth_back_button.dart';
import 'package:gotogether/features/auth/presentation/widgets/auth_form_scaffold.dart';
import 'package:gotogether/features/auth/presentation/widgets/login_dialogs.dart';
import 'package:gotogether/features/auth/presentation/widgets/password_reset_dialogs.dart';
import 'package:gotogether/features/system_status/presentation/controllers/system_overlay_controller.dart';
import 'package:material_ui/material_ui.dart';

class App48ForgotPasswordScreen extends ConsumerStatefulWidget {
  const App48ForgotPasswordScreen({super.key, this.args = const App48Args()});

  final App48Args args;

  @override
  ConsumerState<App48ForgotPasswordScreen> createState() => _App48ForgotPasswordScreenState();
}

class _App48ForgotPasswordScreenState extends ConsumerState<App48ForgotPasswordScreen> {
  late final TextEditingController _email;

  /// A4: mở từ APP-51 / APP-42 lúc đang đăng nhập.
  bool get _signedIn => widget.args.source.signedIn;

  @override
  void initState() {
    super.initState();
    // Luồng chính bước 1: điền sẵn email mang theo từ màn trước
    _email = TextEditingController(text: widget.args.email ?? '');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _controller.trackView(widget.args.source);
    });
  }

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  App48ForgotPasswordController get _controller =>
      ref.read(app48ForgotPasswordControllerProvider.notifier);

  // AC-02
  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final effect = await _controller.submit(_email.text);
    if (!mounted) return;
    switch (effect) {
      case ForgotNoEffect():
        break;
      case ForgotGoToOtp(:final sent):
        // Luồng chính bước 5: APP-04 luồng 2. "Đổi email" / quay lại ở APP-04 thì về đây, giữ email
        await context.push<void>(
          Routes.app04Otp,
          extra: App04OtpArgs(
            sent: sent,
            flow: OtpFlow.resetPassword,
            canChangeEmail: !_signedIn, // A4: ẩn "Đổi email"
            forgotSource: widget.args.source,
          ),
        );
      case ForgotShowDialog(:final msgCode):
        if (msgCode == MsgCode.MSG_48_07) {
          // E6: "Thử lại" gửi lại, "Đóng" ở lại màn hình; lần lỗi không tính vào giới hạn (máy chủ)
          final retry = await showForgotSendFailedDialog(context);
          if (mounted && retry) await _submit();
        } else {
          // E5: popup khóa dùng chung, ở lại APP-48
          await showLoginErrorDialog(context, msgCode);
        }
    }
  }

  /// AC-03, A1: về APP-03; mở từ APP-51 / APP-42 thì về đúng màn hình đó (A4).
  void _leave() {
    if (context.canPop()) {
      context.pop();
      return;
    }
    context.go(Routes.app03Login, extra: App03LoginArgs(prefillIdentifier: widget.args.email));
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(app48ForgotPasswordControllerProvider);
    // E7: banner chung đầu màn hình (APP-47), đóng được, không khóa app (QĐ-22)
    ref.listenErrorBanner(
      app48ForgotPasswordControllerProvider.select((s) => s.banner),
      onRetry: _submit,
    );
    final busy = state.isSubmitting;

    return PopScope(
      // BR-07: đang gửi thì nút quay lại của hệ thống không làm gì
      canPop: !busy && context.canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !busy) _leave();
      },
      child: AuthFormScaffold(
        // STT 6, 7: cố định dưới đáy màn hình
        bottom: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // STT 6: luôn bấm được, trừ lúc đang xử lý (BR-07)
            GtButton(label: 'Gửi mã xác nhận', isLoading: busy, onPressed: busy ? null : _submit),
            if (!_signedIn) ...[
              const SizedBox(height: GtSpace.s4),
              // STT 7: ẩn khi mở từ APP-51, APP-42 (A4)
              GtTextLink(label: 'Quay lại đăng nhập', expand: true, onTap: busy ? null : _leave),
            ],
          ],
        ),
        children: [
          // STT 1
          Align(
            alignment: Alignment.centerLeft,
            child: AuthBackButton(onPressed: busy ? null : _leave),
          ),
          const SizedBox(height: GtSpace.s5),
          const _ForgotHeader(),
          const SizedBox(height: GtSpace.s6),
          // STT 4, 5: ô Email và dòng báo lỗi
          GtTextField(
            label: 'Email đã đăng ký',
            controller: _email,
            placeholder: 'ten@email.com',
            errorText: state.emailError,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.send,
            autofillHints: const [AutofillHints.email],
            maxLength: emailMaxLength,
            clearable: !_signedIn,
            autocorrect: false,
            // A4: khóa không sửa khi mở từ APP-51 / APP-42
            readOnly: _signedIn,
            enabled: !busy,
            onChanged: (_) => _controller.clearEmailError(), // AC-01
            onSubmitted: (_) => _submit(),
          ),
        ],
      ),
    );
  }
}

/// STT 2, 3: biểu tượng, tiêu đề, mô tả.
class _ForgotHeader extends StatelessWidget {
  const _ForgotHeader();

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return Column(
      children: [
        // Biểu tượng khóa giúp nhận ra ngay đây là màn hình lấy lại mật khẩu
        ExcludeSemantics(
          child: Container(
            width: 88,
            height: 88,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: c.actionTint, shape: BoxShape.circle),
            child: GtIcon(GtIconName.lock, size: 44, color: c.actionText),
          ),
        ),
        const SizedBox(height: GtSpace.s4),
        Semantics(
          header: true,
          child: Text(
            'Quên mật khẩu?',
            textAlign: TextAlign.center,
            style: GtTextStyles.displayXl.copyWith(color: c.textPrimary),
          ),
        ),
        const SizedBox(height: GtSpace.s2),
        Text(
          'Nhập email đã đăng ký. GoTogether sẽ gửi mã xác nhận 6 số để bạn đặt mật khẩu mới.',
          textAlign: TextAlign.center,
          style: GtTextStyles.bodyMd.copyWith(color: c.textSecondary),
        ),
      ],
    );
  }
}
