/// APP-49 Đăng ký – Bước 1: Xác thực email – docs/srs/APP-49.md
library;

import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/auth/domain/email_format.dart';
import 'package:gotogether/features/auth/presentation/controllers/app49_register_controller.dart';
import 'package:gotogether/features/auth/presentation/screens/app03_login_screen.dart';
import 'package:gotogether/features/auth/presentation/screens/app04_otp_screen.dart';
import 'package:gotogether/features/auth/presentation/widgets/register_dialogs.dart';
import 'package:gotogether/features/legal/domain/legal_document.dart';
import 'package:gotogether/features/legal/presentation/screens/legal_document_screen.dart';
import 'package:material_ui/material_ui.dart';

/// Nguồn mở APP-49 (sự kiện `register_view`): từ APP-03, quay lại từ APP-04, phiên đăng ký hết hạn
/// ở APP-52 (MSG-52-09).
enum RegisterSource {
  login('login'),
  otp('otp'),
  registerExpired('register_expired');

  RegisterSource(this.analyticsValue);

  final String analyticsValue;

  static RegisterSource from(Object? extra) => extra is RegisterSource ? extra : login;
}

/// Kết quả APP-49 trả về APP-03 khi người dùng chọn đăng nhập / quên mật khẩu ở popup (E5, E12),
/// để APP-03 điền sẵn email.
class App49Result {
  const App49Result({required this.email, this.forgotPassword = false});

  final String email;

  /// `true`: mở APP-48 điền sẵn email (nút "Quên mật khẩu?" ở MSG-49-06).
  final bool forgotPassword;
}

class App49RegisterScreen extends ConsumerStatefulWidget {
  const App49RegisterScreen({super.key, this.source = RegisterSource.login});

  final RegisterSource source;

  @override
  ConsumerState<App49RegisterScreen> createState() => _App49RegisterScreenState();
}

class _App49RegisterScreenState extends ConsumerState<App49RegisterScreen> {
  final _email = TextEditingController();
  final _emailFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    // AC-03: rời ô Email thì kiểm tra định dạng
    _emailFocus.addListener(() {
      if (!_emailFocus.hasFocus) _controller.validateEmailOnBlur(_email.text);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _trackView(widget.source));
  }

  @override
  void dispose() {
    _email.dispose();
    _emailFocus.dispose();
    super.dispose();
  }

  App49RegisterController get _controller => ref.read(app49RegisterControllerProvider.notifier);

  void _trackView(RegisterSource source) {
    if (!mounted) return;
    ref.read(analyticsTrackerProvider).track('register_view', {'source': source.analyticsValue});
  }

  // AC-06
  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final effect = await _controller.submit(_email.text);
    if (!mounted) return;
    switch (effect) {
      case RegisterNoEffect():
        break;
      case RegisterGoToOtp(:final sent):
        // Luồng chính bước 6: APP-04 luồng 1. A1: quay lại / "Đổi email" thì về đây, giữ email và ô tích
        await context.push<void>(
          Routes.app04Otp,
          extra: App04OtpArgs(
            email: sent.email,
            flow: OtpFlow.register,
            codeExpiresAt: sent.codeExpiresAt,
            resendAvailableAt: sent.resendAvailableAt,
          ),
        );
        _trackView(RegisterSource.otp);
      case RegisterShowDialog(:final msgCode, :final email, :final params):
        await _showDialog(msgCode, email, params);
    }
  }

  Future<void> _showDialog(String msgCode, String email, Map<String, dynamic> params) async {
    switch (msgCode) {
      case MsgCode.MSG_49_06:
        // E5: "Quên mật khẩu?" → APP-48, "Đăng nhập" → APP-03, đều điền sẵn email
        final choice = await showEmailExistsDialog(context);
        if (!mounted || choice == null) return;
        _leaveTo(
          App49Result(email: email, forgotPassword: choice == EmailExistsChoice.forgotPassword),
        );
      case MsgCode.MSG_49_13:
        // E12: "Đăng nhập để khôi phục" → APP-03 điền sẵn email (A8 của APP-03)
        final login = await showPendingDeletionDialog(context, params);
        if (mounted && login) _leaveTo(App49Result(email: email));
      case MsgCode.MSG_49_11:
        // E9: "Thử lại"
        final retry = await showSendFailedDialog(context);
        if (mounted && retry) await _submit();
    }
  }

  /// AC-08, A2: về APP-03; nội dung đã nhập ở APP-49 không được giữ. [result] để APP-03 điền sẵn
  /// email (E5, E12).
  void _leaveTo([App49Result? result]) {
    if (context.canPop()) {
      context.pop(result);
      return;
    }
    // Mở APP-49 không qua APP-03 (vd từ APP-52): thay bằng màn hình đích
    if (result?.forgotPassword ?? false) {
      context.go(Routes.app48ForgotPassword, extra: result!.email);
      return;
    }
    context.go(Routes.app03Login, extra: App03LoginArgs(prefillIdentifier: result?.email));
  }

  // A5, AC-05: mở văn bản ngay trong app, không đổi trạng thái tích (QĐ-73). "Điều khoản sử dụng"
  // và "Chính sách quyền riêng tư" là cùng một văn bản (QĐ-45).
  void _openPolicy(LegalDocumentType type) {
    FocusScope.of(context).unfocus();
    unawaited(openLegalDocument(context, type));
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(app49RegisterControllerProvider);
    final c = context.gt;
    final busy = state.isSubmitting;
    final consentError = msgCatalog[MsgCode.MSG_49_12]!.body;

    return PopScope(
      // AC-08: nút quay lại của hệ thống về APP-03 (kể cả khi không có trang trước)
      canPop: context.canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leaveTo();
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
                        child: _CircleBackButton(onPressed: busy ? null : _leaveTo),
                      ),
                      const SizedBox(height: GtSpace.s4),
                      const _RegisterHeader(),
                      const SizedBox(height: GtSpace.s6),
                      GtTextField(
                        label: 'Email',
                        controller: _email,
                        focusNode: _emailFocus,
                        placeholder: 'ten@email.com',
                        hint: 'Mã xác nhận sẽ gửi tới email này.',
                        errorText: state.emailError,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.done, // AC-09
                        autofillHints: const [AutofillHints.email],
                        maxLength: emailMaxLength,
                        clearable: true,
                        autocorrect: false,
                        enabled: !busy,
                        onChanged: (_) => _controller.clearEmailError(),
                        onSubmitted: (_) => FocusScope.of(context).unfocus(),
                      ),
                      const SizedBox(height: GtSpace.s5),
                      // STT 6: ô tích Điều khoản sử dụng và Chính sách quyền riêng tư
                      _ConsentCheckbox(
                        value: state.acceptTerms,
                        errorText: state.termsError ? consentError : null,
                        enabled: !busy,
                        onToggle: _controller.toggleTerms,
                        parts: [
                          const _Part('Tôi đồng ý với '),
                          _Part.link(
                            'Điều khoản sử dụng',
                            () => _openPolicy(LegalDocumentType.termsPrivacy),
                          ),
                          const _Part(' và '),
                          _Part.link(
                            'Chính sách quyền riêng tư',
                            () => _openPolicy(LegalDocumentType.termsPrivacy),
                          ),
                          const _Part('.'),
                        ],
                      ),
                      const SizedBox(height: GtSpace.s3),
                      // STT 7: ô tích Dữ liệu nhạy cảm
                      _ConsentCheckbox(
                        value: state.acceptSensitiveData,
                        errorText: state.sensitiveError ? consentError : null,
                        enabled: !busy,
                        onToggle: _controller.toggleSensitiveData,
                        parts: [
                          const _Part(
                            'Tôi đồng ý cho GoTogether xử lý vị trí GPS khi check-in và ảnh có '
                            'khuôn mặt khi làm nhiệm vụ (',
                          ),
                          _Part.link(
                            'Chính sách dữ liệu nhạy cảm',
                            () => _openPolicy(LegalDocumentType.sensitiveData),
                          ),
                          const _Part(').'),
                        ],
                      ),
                      const SizedBox(height: GtSpace.s6),
                      if (state.limitError != null) ...[
                        // MSG-49-09: phía trên nút "Gửi mã xác nhận"
                        _InlineError(message: state.limitError!),
                        const SizedBox(height: GtSpace.s3),
                      ],
                      GtButton(
                        label: 'Gửi mã xác nhận',
                        isLoading: busy,
                        // BR-11: khóa tạm khi đang xử lý
                        onPressed: busy ? null : _submit,
                      ),
                      const SizedBox(height: GtSpace.s4),
                      _LoginLink(onTap: busy ? null : _leaveTo),
                    ],
                  ),
                ),
                if (state.banner != null)
                  Positioned(
                    top: GtSpace.s2,
                    left: GtSpace.s4,
                    right: GtSpace.s4,
                    child: _errorBanner(
                      state.banner == RegisterBanner.network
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

  /// E10: banner đầu màn hình, đóng được, không khóa app (QĐ-22).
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

/// STT 1: nút quay lại tròn 48dp, nền trắng, viền mảnh.
class _CircleBackButton extends StatelessWidget {
  const _CircleBackButton({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surfaceCard,
        shape: BoxShape.circle,
        border: Border.all(color: c.borderDefault, width: 2),
      ),
      child: GtIconButton(
        icon: GtIconName.chevronRight,
        tooltip: 'Quay lại',
        flipX: true,
        onPressed: onPressed,
      ),
    );
  }
}

/// STT 2, 3: nhãn bước, tiêu đề, mô tả.
class _RegisterHeader extends StatelessWidget {
  const _RegisterHeader();

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Bước 1 trên 2', style: GtTextStyles.caption.copyWith(color: c.textSecondary)),
        const SizedBox(height: GtSpace.s1),
        Semantics(
          header: true,
          child: Text(
            'Tạo tài khoản',
            style: GtTextStyles.displayXl.copyWith(color: c.textPrimary),
          ),
        ),
        const SizedBox(height: GtSpace.s2),
        Text(
          'Nhập email của bạn. GoTogether sẽ gửi mã 6 số để xác nhận email.',
          style: GtTextStyles.bodyMd.copyWith(color: c.textSecondary),
        ),
      ],
    );
  }
}

/// Một đoạn chữ của nội dung ô tích; [onTap] khác `null` là cụm gạch chân (A5).
class _Part {
  const _Part(this.text) : onTap = null;
  const _Part.link(this.text, this.onTap);

  final String text;
  final VoidCallback? onTap;
}

/// Ô tích đồng ý (BR-09): bấm chữ thường thì đổi trạng thái (AC-04), bấm cụm gạch chân thì mở trang
/// tương ứng và không đổi trạng thái (AC-05).
class _ConsentCheckbox extends StatefulWidget {
  const _ConsentCheckbox({
    required this.value,
    required this.errorText,
    required this.enabled,
    required this.onToggle,
    required this.parts,
  });

  final bool value;
  final String? errorText;
  final bool enabled;
  final VoidCallback onToggle;
  final List<_Part> parts;

  @override
  State<_ConsentCheckbox> createState() => _ConsentCheckboxState();
}

class _ConsentCheckboxState extends State<_ConsentCheckbox> {
  final _recognizers = <TapGestureRecognizer>[];

  @override
  void dispose() {
    _disposeRecognizers();
    super.dispose();
  }

  void _disposeRecognizers() {
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final style = GtTextStyles.bodySm.copyWith(color: c.textPrimary);
    final link = style.copyWith(fontWeight: FontWeight.w800, decoration: TextDecoration.underline);
    _disposeRecognizers();
    final spans = <TextSpan>[];
    for (final p in widget.parts) {
      if (p.onTap == null) {
        spans.add(TextSpan(text: p.text));
        continue;
      }
      final recognizer = TapGestureRecognizer()..onTap = p.onTap;
      _recognizers.add(recognizer);
      spans.add(TextSpan(text: p.text, style: link, recognizer: recognizer));
    }
    return GtCheckbox(
      value: widget.value,
      errorText: widget.errorText,
      onChanged: widget.enabled ? (_) => widget.onToggle() : null,
      label: Text.rich(TextSpan(style: style, children: spans)),
    );
  }
}

/// Dòng báo lỗi có icon (MSG-49-09), cùng kiểu dòng báo lỗi dưới ô nhập.
class _InlineError extends StatelessWidget {
  const _InlineError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return Semantics(
      liveRegion: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: GtIcon(GtIconName.warning, size: GtSize.iconSm, color: c.dangerText),
          ),
          const SizedBox(width: GtSpace.s2),
          Expanded(
            child: Text(message, style: GtTextStyles.bodySm.copyWith(color: c.dangerText)),
          ),
        ],
      ),
    );
  }
}

/// STT 11: "Đã có tài khoản? Đăng nhập" (A2).
class _LoginLink extends StatelessWidget {
  const _LoginLink({required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(GtRadius.xs),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: GtSize.touchMin),
          child: Center(
            child: Text.rich(
              TextSpan(
                text: 'Đã có tài khoản? ',
                style: GtTextStyles.bodyMd.copyWith(color: c.textSecondary),
                children: [
                  TextSpan(
                    text: 'Đăng nhập',
                    style: GtTextStyles.labelMd.copyWith(color: c.actionText),
                  ),
                ],
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
