/// APP-51 Đổi mật khẩu – docs/srs/APP-51.md
library;

import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/auth/domain/credential_rules.dart';
import 'package:gotogether/features/auth/presentation/auth_route_args.dart';
import 'package:gotogether/features/auth/presentation/widgets/password_requirement_list.dart';
import 'package:gotogether/features/settings/presentation/controllers/app51_change_password_controller.dart';
import 'package:gotogether/features/settings/presentation/widgets/change_password_dialogs.dart';
import 'package:gotogether/features/system_status/presentation/controllers/system_overlay_controller.dart';
import 'package:material_ui/material_ui.dart';

class App51ChangePasswordScreen extends ConsumerStatefulWidget {
  const App51ChangePasswordScreen({super.key, this.email});

  /// Email tài khoản, điền sẵn và khóa ở APP-48 khi bấm "Quên mật khẩu hiện tại?" (A1).
  final String? email;

  @override
  ConsumerState<App51ChangePasswordScreen> createState() => _App51ChangePasswordScreenState();
}

class _App51ChangePasswordScreenState extends ConsumerState<App51ChangePasswordScreen> {
  final _current = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _currentFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted) _controller.trackView();
    });
  }

  @override
  void dispose() {
    // Mục 11: rời APP-51 thì xóa mật khẩu khỏi bộ nhớ
    for (final c in [_current, _password, _confirm]) {
      c
        ..clear()
        ..dispose();
    }
    _currentFocus.dispose();
    _passwordFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  App51ChangePasswordController get _controller =>
      ref.read(app51ChangePasswordControllerProvider.notifier);

  bool get _hasInput =>
      _current.text.isNotEmpty || _password.text.isNotEmpty || _confirm.text.isNotEmpty;

  // AC-04
  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final effect = await _controller.submit(
      current: _current.text,
      password: _password.text,
      confirm: _confirm.text,
    );
    if (!mounted) return;
    switch (effect) {
      case ChangePasswordNoEffect():
        break;
      case ChangePasswordFieldError(:final field):
        switch (field) {
          case ChangePasswordField.current:
            _currentFocus.requestFocus();
          case ChangePasswordField.password:
            _passwordFocus.requestFocus();
          case ChangePasswordField.confirm:
            _confirmFocus.requestFocus();
        }
      case ChangePasswordDone():
        // Luồng chính bước 8: APP-42 hiện toast MSG-51-06
        context.pop(true);
      case ChangePasswordLocked(:final params):
        // E3: "Quên mật khẩu?" đi luồng A1; "Đã hiểu" ở lại, vẫn đăng nhập
        final forgot = await showChangePasswordLockedDialog(context, params);
        if (mounted && forgot) _openForgot();
    }
  }

  // AC-03, A1: APP-48 với email tài khoản điền sẵn và khóa (A4 của APP-48)
  void _openForgot() {
    FocusScope.of(context).unfocus();
    unawaited(
      context.push(
        Routes.app48ForgotPassword,
        extra: App48Args(email: widget.email, source: ForgotPasswordSource.changePassword),
      ),
    );
  }

  // AC-05, A2: có ô đã nhập thì hỏi MSG-51-08, không thì về APP-42 ngay
  Future<void> _askLeave() async {
    if (ref.read(app51ChangePasswordControllerProvider).isSubmitting) return;
    FocusScope.of(context).unfocus();
    if (_hasInput && !await showLeaveChangePasswordDialog(context)) return;
    if (mounted) context.pop(false);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(app51ChangePasswordControllerProvider);
    // E4: banner chung đầu màn hình (APP-47), đóng được, không khóa app (QĐ-22)
    ref.listenErrorBanner(
      app51ChangePasswordControllerProvider.select((s) => s.banner),
      onRetry: _submit,
    );
    final busy = state.isSubmitting;
    final c = context.gt;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_askLeave()); // AC-05
      },
      child: Scaffold(
        backgroundColor: c.surfacePage,
        appBar: GtAppBar(title: 'Đổi mật khẩu', showBack: true, onBack: busy ? null : _askLeave),
        body: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => FocusScope.of(context).unfocus(),
          child: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      GtSpace.s5,
                      GtSpace.s4,
                      GtSpace.s5,
                      GtSpace.s5,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // STT 2: Mật khẩu hiện tại
                        GtTextField(
                          label: 'Mật khẩu hiện tại',
                          required: true,
                          controller: _current,
                          focusNode: _currentFocus,
                          errorText: state.currentError,
                          isPassword: true, // BR-07, AC-02
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.password],
                          maxLength: passwordMaxLength,
                          enabled: !busy,
                          onChanged: (v) => _controller.onCurrentChanged(v, _password.text),
                          onSubmitted: (_) => _passwordFocus.requestFocus(),
                        ),
                        // STT 3: Quên mật khẩu hiện tại?
                        Align(
                          alignment: Alignment.centerRight,
                          child: GtTextLink(
                            label: 'Quên mật khẩu hiện tại?',
                            onTap: busy ? null : _openForgot,
                          ),
                        ),
                        const SizedBox(height: GtSpace.s3),
                        // STT 4, 5: Mật khẩu mới + danh sách điều kiện
                        GtTextField(
                          label: 'Mật khẩu mới',
                          required: true,
                          controller: _password,
                          focusNode: _passwordFocus,
                          placeholder: '$passwordMinLength–$passwordMaxLength ký tự',
                          errorText: state.passwordError,
                          isPassword: true,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.newPassword],
                          maxLength: passwordMaxLength,
                          enabled: !busy,
                          onChanged: (v) => _controller.onPasswordChanged(v, _current.text),
                          onSubmitted: (_) => _confirmFocus.requestFocus(),
                        ),
                        const SizedBox(height: GtSpace.s3),
                        PasswordRequirementList(
                          rules: state.rules,
                          differentFromCurrent: state.differentFromCurrent,
                        ),
                        const SizedBox(height: GtSpace.s5),
                        // STT 6: Xác nhận mật khẩu mới
                        GtTextField(
                          label: 'Xác nhận mật khẩu mới',
                          required: true,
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
                        const SizedBox(height: GtSpace.s5),
                        // STT 8: khung ghi chú đăng xuất thiết bị khác (BR-05)
                        const _SignOutNote(),
                      ],
                    ),
                  ),
                ),
                // STT 9: nút cố định dưới đáy, khóa tạm khi đang xử lý (BR-07)
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: c.surfaceCard,
                    border: Border(top: BorderSide(color: c.borderHairline)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      GtSpace.s5,
                      GtSpace.s3,
                      GtSpace.s5,
                      GtSpace.s3,
                    ),
                    child: GtButton(
                      label: 'Cập nhật mật khẩu',
                      isLoading: busy,
                      onPressed: busy ? null : _submit,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SignOutNote extends StatelessWidget {
  const _SignOutNote();

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: GtSpace.s4, vertical: GtSpace.s3),
      decoration: BoxDecoration(
        color: c.warningTint,
        borderRadius: BorderRadius.circular(GtRadius.md),
      ),
      child: Text(
        'Sau khi đổi, các thiết bị khác đang đăng nhập tài khoản này sẽ bị đăng xuất.',
        style: GtTextStyles.bodySm.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600),
      ),
    );
  }
}
