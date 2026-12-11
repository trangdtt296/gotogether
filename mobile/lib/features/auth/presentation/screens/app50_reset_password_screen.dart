/// APP-50 Đặt mật khẩu mới – docs/srs/APP-50.md
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/auth/session_repository.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/auth/domain/credential_rules.dart';
import 'package:gotogether/features/auth/presentation/auth_route_args.dart';
import 'package:gotogether/features/auth/presentation/controllers/app50_reset_password_controller.dart';
import 'package:gotogether/features/auth/presentation/widgets/auth_back_button.dart';
import 'package:gotogether/features/auth/presentation/widgets/auth_form_scaffold.dart';
import 'package:gotogether/features/auth/presentation/widgets/login_dialogs.dart';
import 'package:gotogether/features/auth/presentation/widgets/password_requirement_list.dart';
import 'package:gotogether/features/auth/presentation/widgets/password_reset_dialogs.dart';
import 'package:gotogether/features/system_status/presentation/controllers/system_overlay_controller.dart';
import 'package:material_ui/material_ui.dart';

class App50ResetPasswordScreen extends ConsumerStatefulWidget {
  const App50ResetPasswordScreen({super.key, required this.args});

  final App50Args args;

  @override
  ConsumerState<App50ResetPasswordScreen> createState() => _App50ResetPasswordScreenState();
}

class _App50ResetPasswordScreenState extends ConsumerState<App50ResetPasswordScreen> {
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _passwordFocus = FocusNode();
  final _confirmFocus = FocusNode();

  /// A2: tạo mật khẩu lần đầu từ APP-42.
  bool get _creating => widget.args.source == ForgotPasswordSource.createPassword;

  @override
  void dispose() {
    // Mục 11: rời APP-50 thì xóa mật khẩu khỏi bộ nhớ
    _password.clear();
    _confirm.clear();
    _password.dispose();
    _confirm.dispose();
    _passwordFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  App50ResetPasswordController get _controller =>
      ref.read(app50ResetPasswordControllerProvider.notifier);

  String get _token => widget.args.session.verificationToken;

  // AC-03
  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final effect = await _controller.submit(
      resetToken: _token,
      password: _password.text,
      confirm: _confirm.text,
    );
    if (!mounted) return;
    switch (effect) {
      case ResetNoEffect():
        break;
      case ResetFieldError(:final field, :final clearFields):
        if (clearFields) {
          _password.clear();
          _confirm.clear();
        }
        (field == ResetField.password ? _passwordFocus : _confirmFocus).requestFocus();
      case ResetDone(:final passwordCreated):
        await _finish(passwordCreated: passwordCreated);
      case ResetSessionExpired():
        // E5: "Gửi lại mã" mở APP-48 với email điền sẵn
        await showResetSessionExpiredDialog(context);
        if (mounted) _backToForgot();
      case ResetAccountLocked():
        await showLoginErrorDialog(context, MsgCode.MSG_01_05);
        if (!mounted) return;
        await ref.read(sessionRepositoryProvider).clear();
        if (mounted) context.go(Routes.app03Login);
    }
  }

  /// Luồng chính bước 7; A2.
  Future<void> _finish({required bool passwordCreated}) async {
    if (passwordCreated && widget.args.source.signedIn) {
      // A2: giữ phiên, về APP-42 kèm toast MSG-50-09
      showGtToast(msgBody(MsgCode.MSG_50_09));
      _returnToOrigin();
      return;
    }
    if (widget.args.source.signedIn) {
      // BR-06: máy chủ đã hủy mọi phiên, kể cả thiết bị đang dùng; app không tự đăng nhập
      await ref.read(sessionRepositoryProvider).clear();
      if (!mounted) return;
    }
    // Luồng chính bước 7: APP-03, toast MSG-50-03, ô thứ nhất điền sẵn email (A6 của APP-03)
    context.go(
      Routes.app03Login,
      extra: App03LoginArgs(
        source: LoginSource.resetPassword,
        prefillIdentifier: widget.args.email,
        passwordResetDone: true,
      ),
    );
  }

  /// E5: về APP-48 (màn hình dưới APP-50 trong ngăn xếp giữ sẵn email); không có thì mở APP-48 mới.
  void _backToForgot() {
    if (context.canPop()) {
      context.pop();
      return;
    }
    context.go(
      Routes.app48ForgotPassword,
      extra: App48Args(
        email: widget.args.email,
        source: widget.args.source.signedIn
            ? widget.args.source
            : ForgotPasswordSource.resetExpired,
      ),
    );
  }

  // AC-04, A1: hỏi xác nhận trước khi hủy
  Future<void> _askLeave() async {
    if (ref.read(app50ResetPasswordControllerProvider).isSubmitting) return;
    FocusScope.of(context).unfocus();
    final leave = await showLeaveResetDialog(context);
    if (!mounted || !leave) return;
    _controller.cancelSession(_token);
    _returnToOrigin();
  }

  /// A1 bước 2: về màn hình đã mở luồng. Đang đăng nhập (APP-51 / APP-42): bỏ APP-50 và APP-48 khỏi
  /// ngăn xếp; còn lại về APP-03.
  void _returnToOrigin() {
    if (widget.args.source.signedIn) {
      final router = GoRouter.of(context)..pop(); // APP-50
      if (router.canPop()) router.pop(); // APP-48
      return;
    }
    context.go(Routes.app03Login, extra: App03LoginArgs(prefillIdentifier: widget.args.email));
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(app50ResetPasswordControllerProvider);
    // E6: banner chung đầu màn hình (APP-47), đóng được, không khóa app (QĐ-22)
    ref.listenErrorBanner(
      app50ResetPasswordControllerProvider.select((s) => s.banner),
      onRetry: _submit,
    );
    final busy = state.isSubmitting;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_askLeave()); // AC-04
      },
      child: AuthFormScaffold(
        children: [
          // STT 1
          Align(
            alignment: Alignment.centerLeft,
            child: AuthBackButton(onPressed: busy ? null : _askLeave),
          ),
          const SizedBox(height: GtSpace.s4),
          _ResetHeader(email: widget.args.email, creating: _creating),
          const SizedBox(height: GtSpace.s6),
          // STT 4, 5: Mật khẩu mới + danh sách điều kiện
          GtTextField(
            label: 'Mật khẩu mới',
            controller: _password,
            focusNode: _passwordFocus,
            placeholder: '$passwordMinLength–$passwordMaxLength ký tự',
            errorText: state.passwordError,
            isPassword: true, // BR-08: nút ẩn / hiện riêng, mặc định ẩn (AC-02)
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.newPassword],
            maxLength: passwordMaxLength,
            enabled: !busy,
            onChanged: _controller.onPasswordChanged, // AC-01
            onSubmitted: (_) => _confirmFocus.requestFocus(),
          ),
          const SizedBox(height: GtSpace.s3),
          PasswordRequirementList(rules: state.rules),
          const SizedBox(height: GtSpace.s5),
          // STT 6: Xác nhận mật khẩu mới
          GtTextField(
            label: 'Xác nhận mật khẩu mới',
            controller: _confirm,
            focusNode: _confirmFocus,
            placeholder: 'Nhập lại mật khẩu mới',
            errorText: state.confirmError,
            isPassword: true,
            textInputAction: TextInputAction.done,
            maxLength: passwordMaxLength,
            enabled: !busy,
            onChanged: (_) => _controller.onConfirmChanged(),
            onSubmitted: (_) => unawaited(_submit()),
          ),
          const SizedBox(height: GtSpace.s6),
          // STT 8: luôn bấm được, trừ lúc đang xử lý (BR-08)
          GtButton(label: 'Lưu mật khẩu', isLoading: busy, onPressed: busy ? null : _submit),
        ],
      ),
    );
  }
}

/// STT 2, 3: tiêu đề ("Tạo mật khẩu" ở A2), mô tả kèm email in đậm.
class _ResetHeader extends StatelessWidget {
  const _ResetHeader({required this.email, required this.creating});

  final String email;
  final bool creating;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final body = GtTextStyles.bodyMd.copyWith(color: c.textSecondary);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            creating ? 'Tạo mật khẩu' : 'Đặt mật khẩu mới',
            style: GtTextStyles.displayXl.copyWith(color: c.textPrimary),
          ),
        ),
        const SizedBox(height: GtSpace.s2),
        Text.rich(
          TextSpan(
            style: body,
            children: [
              const TextSpan(text: 'Tạo mật khẩu mới cho tài khoản '),
              TextSpan(
                text: email,
                style: body.copyWith(color: c.textPrimary, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
