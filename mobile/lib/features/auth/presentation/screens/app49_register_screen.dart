/// APP-49 Đăng ký – Bước 1: Xác thực email – docs/srs/APP-49.md
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/auth/domain/email_format.dart';
import 'package:gotogether/features/auth/domain/otp_models.dart';
import 'package:gotogether/features/auth/presentation/auth_route_args.dart';
import 'package:gotogether/features/auth/presentation/controllers/app49_register_controller.dart';
import 'package:gotogether/features/auth/presentation/widgets/auth_form_scaffold.dart';
import 'package:gotogether/features/auth/presentation/widgets/register_dialogs.dart';
import 'package:gotogether/features/legal/domain/legal_document.dart';
import 'package:gotogether/features/legal/presentation/open_legal_document.dart';
import 'package:gotogether/features/system_status/presentation/controllers/system_overlay_controller.dart';
import 'package:material_ui/material_ui.dart';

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
    if (mounted) _controller.trackView(source);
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
          extra: App04OtpArgs(sent: sent, flow: OtpFlow.register),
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
      context.go(
        Routes.app48ForgotPassword,
        extra: App48Args(email: result!.email, source: ForgotPasswordSource.register),
      );
      return;
    }
    context.go(Routes.app03Login, extra: App03LoginArgs(prefillIdentifier: result?.email));
  }

  // A5, AC-05: mở trang web của văn bản bằng trình duyệt trong app, không đổi trạng thái tích
  // (thay QĐ-73, docs/ba-notes.md). "Điều khoản sử dụng"
  // và "Chính sách quyền riêng tư" là cùng một văn bản (QĐ-45).
  void _openPolicy(LegalDocumentType type) {
    FocusScope.of(context).unfocus();
    unawaited(openLegalDocument(context, type));
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(app49RegisterControllerProvider);
    // E10: banner chung đầu màn hình (APP-47), đóng được, không khóa app (QĐ-22)
    ref.listenErrorBanner(
      app49RegisterControllerProvider.select((s) => s.banner),
      onRetry: _submit,
    );
    final busy = state.isSubmitting;
    final consentError = msgBody(MsgCode.MSG_49_12);

    return PopScope(
      // AC-08: nút quay lại của hệ thống về APP-03 (kể cả khi không có trang trước)
      // BR-11: đang gửi thì nút quay lại của hệ thống không làm gì
      canPop: !busy && context.canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !busy) _leaveTo();
      },
      child: AuthFormScaffold(
        // Nút cố định dưới đáy màn hình
        bottom: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (state.limitError case final limitError?) ...[
              // MSG-49-09: phía trên nút "Gửi mã xác nhận"
              GtInlineError(message: limitError),
              const SizedBox(height: GtSpace.s3),
            ],
            GtButton(
              label: 'Gửi mã xác nhận',
              isLoading: busy,
              // BR-11: khóa tạm khi đang xử lý
              onPressed: busy ? null : _submit,
            ),
            const SizedBox(height: GtSpace.s4),
            // STT 11: "Đã có tài khoản? Đăng nhập" (A2)
            GtTextLink(
              prefix: 'Đã có tài khoản? ',
              label: 'Đăng nhập',
              expand: true,
              onTap: busy ? null : _leaveTo,
            ),
          ],
        ),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: GtBackButton(onPressed: busy ? null : _leaveTo),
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
          // STT 6: ô tích Điều khoản sử dụng và Chính sách quyền riêng tư. Bấm chữ thường thì đổi
          // trạng thái (AC-04), bấm cụm gạch chân thì mở văn bản, không đổi trạng thái (AC-05).
          GtCheckbox(
            value: state.acceptTerms,
            errorText: state.termsError ? consentError : null,
            onChanged: busy ? null : (_) => _controller.toggleTerms(),
            label: GtLinkedText(
              parts: [
                const GtTextPart('Tôi đồng ý với '),
                GtTextPart.link(
                  'Điều khoản sử dụng',
                  () => _openPolicy(LegalDocumentType.termsPrivacy),
                ),
                const GtTextPart(' và '),
                GtTextPart.link(
                  'Chính sách quyền riêng tư',
                  () => _openPolicy(LegalDocumentType.termsPrivacy),
                ),
                const GtTextPart('.'),
              ],
            ),
          ),
          const SizedBox(height: GtSpace.s3),
          // STT 7: ô tích Dữ liệu nhạy cảm
          GtCheckbox(
            value: state.acceptSensitiveData,
            errorText: state.sensitiveError ? consentError : null,
            onChanged: busy ? null : (_) => _controller.toggleSensitiveData(),
            label: GtLinkedText(
              parts: [
                const GtTextPart(
                  'Tôi đồng ý cho GoTogether xử lý vị trí GPS khi check-in và ảnh có '
                  'khuôn mặt khi làm nhiệm vụ (',
                ),
                GtTextPart.link(
                  'Chính sách dữ liệu nhạy cảm',
                  () => _openPolicy(LegalDocumentType.sensitiveData),
                ),
                const GtTextPart(').'),
              ],
            ),
          ),
        ],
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
