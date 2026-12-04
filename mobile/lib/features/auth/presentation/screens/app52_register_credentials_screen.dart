/// APP-52 Đăng ký – Bước 2: Tạo tên đăng nhập và mật khẩu – docs/srs/APP-52.md
library;

import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/auth/domain/credential_rules.dart';
import 'package:gotogether/features/auth/domain/otp_models.dart';
import 'package:gotogether/features/auth/presentation/controllers/app52_register_credentials_controller.dart';
import 'package:gotogether/features/auth/presentation/screens/app03_login_screen.dart';
import 'package:gotogether/features/auth/presentation/screens/app49_register_screen.dart';
import 'package:gotogether/features/auth/presentation/widgets/auth_back_button.dart';
import 'package:gotogether/features/auth/presentation/widgets/password_requirement_list.dart';
import 'package:gotogether/features/auth/presentation/widgets/register_credentials_dialogs.dart';
import 'package:gotogether/features/auth/presentation/widgets/register_dialogs.dart';
import 'package:material_ui/material_ui.dart';

/// Tham số khi mở APP-52 từ APP-04 luồng 1 (truyền qua `extra` của go_router).
class App52Args {
  const App52Args({required this.email, required this.session});

  /// Email đã xác thực ở APP-04 (BR-03), chỉ đọc.
  final String email;

  /// Phiên đăng ký dùng 1 lần, 30 phút (BR-12 của APP-04). Chỉ giữ trong bộ nhớ.
  final VerifyOtpResponse session;
}

class App52RegisterCredentialsScreen extends ConsumerStatefulWidget {
  const App52RegisterCredentialsScreen({super.key, required this.args});

  final App52Args args;

  @override
  ConsumerState<App52RegisterCredentialsScreen> createState() =>
      _App52RegisterCredentialsScreenState();
}

class _App52RegisterCredentialsScreenState extends ConsumerState<App52RegisterCredentialsScreen> {
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _usernameFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmFocus = FocusNode();
  final GlobalKey _usernameKey = GlobalKey();
  final GlobalKey _passwordKey = GlobalKey();
  final GlobalKey _confirmKey = GlobalKey();
  late final UsernameInputFormatter _usernameFormatter;

  /// Bộ lọc vừa loại ký tự không hợp lệ khỏi chuỗi dán; xử lý tiếp ở `onChanged` (E2).
  bool _pasteRejected = false;

  @override
  void initState() {
    super.initState();
    _usernameFormatter = UsernameInputFormatter(onPasteRejected: () => _pasteRejected = true);
    // AC-02: rời ô Tên đăng nhập thì kiểm tra
    _usernameFocus.addListener(() {
      if (!_usernameFocus.hasFocus) _controller.onUsernameBlur(_username.text);
    });
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted) _controller.trackView();
    });
  }

  @override
  void dispose() {
    // BR-08: rời APP-52 thì 2 ô mật khẩu bị xóa
    _password.clear();
    _confirm.clear();
    _username.dispose();
    _password.dispose();
    _confirm.dispose();
    _usernameFocus.dispose();
    _passwordFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  App52RegisterCredentialsController get _controller =>
      ref.read(app52RegisterCredentialsControllerProvider.notifier);

  // AC-01
  void _onUsernameChanged(String value) {
    final rejected = _pasteRejected;
    _pasteRejected = false;
    _controller.onUsernameChanged(value, pasteRejected: rejected);
  }

  // AC-06: điền tên gợi ý vào ô
  void _pickSuggestion(String name) {
    final picked = _controller.pickSuggestion(name);
    _username.value = TextEditingValue(
      text: picked,
      selection: TextSelection.collapsed(offset: picked.length),
    );
  }

  // AC-05, AC-08
  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final effect = await _controller.submit(
      verificationToken: widget.args.session.verificationToken,
      username: _username.text,
      password: _password.text,
      confirm: _confirm.text,
    );
    if (!mounted) return;
    switch (effect) {
      case CredentialsNoEffect():
        break;
      case CredentialsFieldError(:final field):
        _focusField(field);
      case CredentialsRegistered(:final path, :final toastMsgCode):
        // TODO(KAN-30): hiện toast MSG-52-08 ở đầu APP-05 khi APP-05 / toast toàn cục có sẵn
        context.go(path, extra: toastMsgCode);
      case CredentialsSessionExpired():
        // E7: "Đăng ký lại" về APP-49 với email điền sẵn
        await showRegisterSessionExpiredDialog(context);
        if (mounted) _leaveToRegister(RegisterSource.registerExpired);
      case CredentialsEmailExists():
        // E8: MSG-49-06, "Đăng nhập" về APP-03; "Quên mật khẩu?" về APP-48 (cùng popup của APP-49)
        final choice = await showEmailExistsDialog(context);
        if (!mounted || choice == null) return;
        if (choice == EmailExistsChoice.forgotPassword) {
          context.go(Routes.app48ForgotPassword, extra: widget.args.email);
        } else {
          context.go(
            Routes.app03Login,
            extra: App03LoginArgs(prefillIdentifier: widget.args.email),
          );
        }
    }
  }

  /// Luồng chính bước 5: cuộn tới và đưa con trỏ vào ô lỗi đầu tiên.
  void _focusField(CredentialsField field) {
    final (key, focus) = switch (field) {
      CredentialsField.username => (_usernameKey, _usernameFocus),
      CredentialsField.password => (_passwordKey, _passwordFocus),
      CredentialsField.confirm => (_confirmKey, _confirmFocus),
    };
    final target = key.currentContext;
    if (target != null) {
      Scrollable.ensureVisible(
        target,
        alignment: 0.2,
        duration: context.gtReduceMotion ? Duration.zero : GtDurations.base,
      );
    }
    focus.requestFocus();
  }

  // AC-07, A2: hỏi xác nhận trước khi thoát
  Future<void> _askLeave() async {
    if (ref.read(app52RegisterCredentialsControllerProvider).isSubmitting) return;
    FocusScope.of(context).unfocus();
    final leave = await showLeaveRegisterDialog(context);
    if (!mounted || !leave) return;
    // "Thoát": hủy phiên đăng ký, về APP-49 (muốn đăng ký tiếp phải nhận mã mới)
    _controller.cancelSession(widget.args.session.verificationToken);
    _leaveToRegister(RegisterSource.otp);
  }

  /// Về APP-49 (màn hình trước trong ngăn xếp giữ sẵn email); mở APP-52 không qua APP-49 thì thay
  /// bằng APP-49 mới.
  void _leaveToRegister(RegisterSource source) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.app49Register, extra: source);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(app52RegisterCredentialsControllerProvider);
    final c = context.gt;
    final busy = state.isSubmitting;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_askLeave()); // AC-07
      },
      child: Scaffold(
        backgroundColor: c.surfacePage,
        body: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => FocusScope.of(context).unfocus(),
          child: SafeArea(
            child: Stack(
              children: [
                SingleChildScrollView(
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(
                    GtSpace.s5,
                    GtSpace.s2,
                    GtSpace.s5,
                    GtSpace.s5,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: AuthBackButton(onPressed: busy ? null : _askLeave),
                      ),
                      const SizedBox(height: GtSpace.s4),
                      _CredentialsHeader(email: widget.args.email),
                      const SizedBox(height: GtSpace.s6),
                      // STT 4: Tên đăng nhập
                      GtTextField(
                        key: _usernameKey,
                        label: 'Tên đăng nhập',
                        controller: _username,
                        focusNode: _usernameFocus,
                        placeholder: 'vd: minhanh_hn',
                        // MSG-52-07 là dòng chữ xám dưới ô (E6); thường thì hiện dòng gợi ý
                        hint:
                            state.usernameNotice ??
                            '$usernameMinLength–$usernameMaxLength ký tự: chữ thường không dấu, '
                                'số, dấu gạch dưới _',
                        errorText: state.usernameError,
                        showSuccess: state.usernameStatus == UsernameCheckStatus.available,
                        isChecking: state.usernameStatus == UsernameCheckStatus.checking,
                        keyboardType: TextInputType.text,
                        textInputAction: TextInputAction.next, // AC-08
                        inputFormatters: [_usernameFormatter],
                        maxLength: usernameMaxLength,
                        autocorrect: false,
                        enabled: !busy,
                        onChanged: _onUsernameChanged,
                        onSubmitted: (_) => _passwordFocus.requestFocus(),
                      ),
                      if (state.suggestions.isNotEmpty) ...[
                        const SizedBox(height: GtSpace.s2),
                        _SuggestionChips(
                          names: state.suggestions,
                          onPick: busy ? null : _pickSuggestion,
                        ),
                      ],
                      const SizedBox(height: GtSpace.s5),
                      // STT 5: Mật khẩu + danh sách điều kiện
                      GtTextField(
                        key: _passwordKey,
                        label: 'Mật khẩu',
                        controller: _password,
                        focusNode: _passwordFocus,
                        placeholder: '$passwordMinLength–$passwordMaxLength ký tự',
                        errorText: state.passwordError,
                        isPassword: true,
                        textInputAction: TextInputAction.next, // AC-08
                        maxLength: passwordMaxLength,
                        enabled: !busy,
                        onChanged: _controller.onPasswordChanged, // AC-03
                        onSubmitted: (_) => _confirmFocus.requestFocus(),
                      ),
                      const SizedBox(height: GtSpace.s3),
                      PasswordRequirementList(rules: state.rules),
                      const SizedBox(height: GtSpace.s5),
                      // STT 6: Xác nhận mật khẩu
                      GtTextField(
                        key: _confirmKey,
                        label: 'Xác nhận mật khẩu',
                        controller: _confirm,
                        focusNode: _confirmFocus,
                        placeholder: 'Nhập lại mật khẩu',
                        errorText: state.confirmError,
                        isPassword: true,
                        textInputAction: TextInputAction.done, // AC-08: ô cuối = Hoàn tất đăng ký
                        maxLength: passwordMaxLength,
                        enabled: !busy,
                        onChanged: (_) => _controller.onConfirmChanged(),
                        onSubmitted: (_) => unawaited(_submit()),
                      ),
                      const SizedBox(height: GtSpace.s6),
                      // STT 8: luôn bấm được, trừ lúc đang xử lý (BR-09)
                      GtButton(
                        label: 'Hoàn tất đăng ký',
                        isLoading: busy,
                        onPressed: busy ? null : _submit,
                      ),
                    ],
                  ),
                ),
                if (state.banner != null)
                  Positioned(
                    top: GtSpace.s2,
                    left: GtSpace.s4,
                    right: GtSpace.s4,
                    child: _errorBanner(
                      state.banner == CredentialsBanner.network
                          ? MsgCode.MSG_47_01
                          : MsgCode.MSG_47_08,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// E9: banner đầu màn hình, đóng được, không khóa app (QĐ-22).
  Widget _errorBanner(String msgCode) {
    final msg = msgCatalog[msgCode]!;
    return GtNetworkBanner(
      title: msg.title,
      message: msg.body,
      onRetry: _submit,
      onDismiss: _controller.dismissBanner,
    );
  }
}

/// STT 2, 3: nhãn bước, tiêu đề, email đã xác thực (chỉ đọc, kèm huy hiệu "Đã xác thực").
class _CredentialsHeader extends StatelessWidget {
  const _CredentialsHeader({required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Bước 2 trên 2', style: GtTextStyles.caption.copyWith(color: c.textSecondary)),
        const SizedBox(height: GtSpace.s1),
        Semantics(
          header: true,
          child: Text(
            'Tạo tên đăng nhập và mật khẩu',
            style: GtTextStyles.displayXl.copyWith(color: c.textPrimary),
          ),
        ),
        const SizedBox(height: GtSpace.s3),
        Semantics(
          label: 'Email đã xác thực: $email',
          excludeSemantics: true,
          child: Row(
            children: [
              Flexible(
                child: Text(
                  email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GtTextStyles.bodyMd.copyWith(color: c.textSecondary),
                ),
              ),
              const SizedBox(width: GtSpace.s2),
              const GtBadge(label: 'Đã xác thực', icon: GtIconName.check, tone: GtTone.success),
            ],
          ),
        ),
      ],
    );
  }
}

/// Tên gợi ý còn trống kèm MSG-52-03 (A1, AC-06): bấm một tên thì điền vào ô. Vùng chạm cao 48.
class _SuggestionChips extends StatelessWidget {
  const _SuggestionChips({required this.names, required this.onPick});

  final List<String> names;
  final ValueChanged<String>? onPick;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return Wrap(
      spacing: GtSpace.s2,
      children: [
        for (final name in names)
          Semantics(
            button: true,
            label: 'Dùng tên $name',
            excludeSemantics: true,
            child: InkWell(
              onTap: onPick == null ? null : () => onPick!(name),
              borderRadius: BorderRadius.circular(GtRadius.lg),
              child: Container(
                constraints: const BoxConstraints(minHeight: GtSize.touchMin),
                padding: const EdgeInsets.symmetric(horizontal: GtSpace.s4),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: c.actionTint,
                  borderRadius: BorderRadius.circular(GtRadius.lg),
                ),
                child: Text(name, style: GtTextStyles.labelMd.copyWith(color: c.actionText)),
              ),
            ),
          ),
      ],
    );
  }
}
