/// APP-04 Nhập mã OTP – docs/srs/APP-04.md
///
/// Dùng chung cho luồng 1 (xác thực email đăng ký, từ APP-49) và luồng 2 (đặt lại mật khẩu, từ
/// APP-48). Chỉ xác thực qua Email (QĐ-40).
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/auth/domain/otp_models.dart';
import 'package:gotogether/features/auth/presentation/auth_route_args.dart';
import 'package:gotogether/features/auth/presentation/controllers/app04_otp_controller.dart';
import 'package:gotogether/features/auth/presentation/widgets/auth_form_scaffold.dart';
import 'package:gotogether/features/auth/presentation/widgets/login_dialogs.dart';
import 'package:gotogether/features/auth/presentation/widgets/otp_dialogs.dart';
import 'package:gotogether/features/auth/presentation/widgets/otp_status_line.dart';
import 'package:gotogether/features/system_status/presentation/controllers/system_overlay_controller.dart';
import 'package:material_ui/material_ui.dart';

class App04OtpScreen extends ConsumerStatefulWidget {
  const App04OtpScreen({super.key, required this.args});

  final App04OtpArgs args;

  @override
  ConsumerState<App04OtpScreen> createState() => _App04OtpScreenState();
}

class _App04OtpScreenState extends ConsumerState<App04OtpScreen> {
  final _code = TextEditingController();
  final _codeFocus = FocusNode();

  App04OtpControllerProvider get _provider => app04OtpControllerProvider(widget.args);

  App04OtpController get _controller => ref.read(_provider.notifier);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _controller.trackView();
    });
  }

  @override
  void dispose() {
    _code.dispose();
    _codeFocus.dispose();
    super.dispose();
  }

  // AC-01, AC-02, AC-03: mỗi lần nội dung 6 ô đổi
  void _onCodeChanged(String code) => _controller.onCodeChanged(code);

  // BR-05: đủ 6 số thì tự kiểm tra
  Future<void> _verify() async {
    final effect = await _controller.verify();
    if (!mounted) return;
    await _handle(effect);
  }

  // AC-04
  Future<void> _resend() async {
    final effect = await _controller.resend();
    if (!mounted) return;
    await _handle(effect);
  }

  Future<void> _retryFromBanner() async {
    final effect = await _controller.retry();
    if (!mounted) return;
    await _handle(effect);
  }

  Future<void> _handle(OtpEffect effect) async {
    switch (effect) {
      case OtpNoEffect():
        final state = ref.read(_provider);
        // E1: lỗi mã thì đưa con trỏ về ô đầu để nhập lại
        // (chờ vẽ lại: lúc đang kiểm tra ô mã bị khóa nên chưa nhận được con trỏ)
        if (state.restartOnInput) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _codeFocus.requestFocus();
          });
        }
      case OtpVerified(:final session):
        // BR-06: luồng 1 → APP-52, luồng 2 → APP-50. Thay APP-04 trong ngăn xếp: thoát APP-52 /
        // APP-50 thì về APP-49 / APP-48 để xác thực lại (BR-07, BR-12)
        if (session.flow == OtpFlow.register) {
          // APP-52 hiển thị email đã xác thực (BR-03)
          context.pushReplacement(
            Routes.app52RegisterCredentials,
            extra: App52Args(email: ref.read(_provider).email, session: session),
          );
        } else {
          context.pushReplacement(
            Routes.app50ResetPassword,
            extra: App50Args(
              email: ref.read(_provider).email,
              session: session,
              source: widget.args.forgotSource,
            ),
          );
        }
      case OtpResent(:final email):
        // A1 bước 2: xóa các ô, toast MSG-04-04
        _code.clear();
        _codeFocus.requestFocus();
        showGtToast(msgBody(MsgCode.MSG_04_04, {'email': email}), icon: GtIconName.mail);
      case OtpShowDialog(:final msgCode):
        await _showDialog(msgCode);
    }
  }

  Future<void> _showDialog(String msgCode) async {
    switch (msgCode) {
      case MsgCode.MSG_01_05:
        // E6: popup khóa dùng chung, "Đã hiểu" thì về APP-03
        await showLoginErrorDialog(context, MsgCode.MSG_01_05);
        if (mounted) context.go(Routes.app03Login);
      case MsgCode.MSG_04_09:
        // E7: "Thử lại" gửi lại mã
        final retry = await showOtpSendFailedDialog(context);
        if (mounted && retry) await _resend();
    }
  }

  /// AC-05, AC-06, A2: về APP-49 (luồng 1) hoặc APP-48 (luồng 2); màn trước giữ nội dung đã nhập.
  void _leave() {
    _controller.trackChange();
    if (context.canPop()) {
      context.pop();
      return;
    }
    final email = ref.read(_provider).email;
    if (widget.args.flow == OtpFlow.register) {
      context.go(Routes.app49Register);
    } else {
      context.go(
        Routes.app48ForgotPassword,
        extra: App48Args(email: email, source: widget.args.forgotSource),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(_provider);
    // E8: banner chung đầu màn hình (APP-47), đóng được, không khóa app (QĐ-22)
    ref.listenErrorBanner(_provider.select((s) => s.banner), onRetry: _retryFromBanner);
    final busy = state.isVerifying || state.isResending;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        // AC-06; BR-11: đang kiểm tra / gửi lại mã thì nút quay lại của hệ thống không làm gì
        if (!didPop && !busy) _leave();
      },
      child: AuthFormScaffold(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: GtBackButton(onPressed: busy ? null : _leave),
          ),
          const SizedBox(height: GtSpace.s4),
          _OtpHeader(
            flow: widget.args.flow,
            email: state.email,
            showChangeEmail: widget.args.canChangeEmail,
            onChangeEmail: busy ? null : _leave,
          ),
          const SizedBox(height: GtSpace.s8),
          GtOtpField(
            controller: _code,
            focusNode: _codeFocus,
            errorText: state.error,
            enabled: !state.isVerifying,
            restartOnInput: state.restartOnInput,
            onChanged: _onCodeChanged,
            onCompleted: (_) => _verify(),
          ),
          const SizedBox(height: GtSpace.s4),
          OtpStatusLine(state: state, onResend: busy ? null : _resend),
          const SizedBox(height: GtSpace.s8),
          OtpSpamHint(ttlMinutes: state.codeTtlMinutes),
        ],
      ),
    );
  }
}

/// STT 2, 3, 4, 5: nhãn luồng, tiêu đề, mô tả kèm email, "Đổi email".
class _OtpHeader extends StatelessWidget {
  const _OtpHeader({
    required this.flow,
    required this.email,
    required this.showChangeEmail,
    required this.onChangeEmail,
  });

  final OtpFlow flow;
  final String email;

  /// Mục 6 STT 5: ẩn "Đổi email" khi mở từ APP-48 lúc đang đăng nhập.
  final bool showChangeEmail;

  /// `null` khi đang xử lý (mờ đi, không bấm được).
  final VoidCallback? onChangeEmail;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final register = flow == OtpFlow.register;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          // STT 2: xanh nhạt (đăng ký) / vàng nhạt (đặt lại mật khẩu)
          child: GtBadge(
            label: register ? 'Xác thực email đăng ký' : 'Đặt lại mật khẩu',
            icon: register ? GtIconName.mail : GtIconName.lock,
            tone: register ? GtTone.info : GtTone.warning,
          ),
        ),
        const SizedBox(height: GtSpace.s3),
        Semantics(
          header: true,
          child: Text(
            'Nhập mã xác nhận',
            style: GtTextStyles.displayXl.copyWith(color: c.textPrimary),
          ),
        ),
        const SizedBox(height: GtSpace.s2),
        Text(
          'Mã 6 số đã được gửi tới email',
          style: GtTextStyles.bodyMd.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: GtSpace.s1),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: GtSpace.s2,
          children: [
            // STT 4: email đầy đủ, in đậm
            Text(email, style: GtTextStyles.labelLg.copyWith(color: c.textPrimary)),
            if (showChangeEmail) GtTextLink(label: 'Đổi email', onTap: onChangeEmail),
          ],
        ),
      ],
    );
  }
}
