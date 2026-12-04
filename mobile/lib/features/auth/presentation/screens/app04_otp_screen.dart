/// APP-04 Nhập mã OTP – docs/srs/APP-04.md
///
/// Dùng chung cho luồng 1 (xác thực email đăng ký, từ APP-49) và luồng 2 (đặt lại mật khẩu, từ
/// APP-48). Chỉ xác thực qua Email (QĐ-40).
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/error/app_failure.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/auth/domain/otp_models.dart';
import 'package:gotogether/features/auth/presentation/controllers/app04_otp_controller.dart';
import 'package:gotogether/features/auth/presentation/screens/app52_register_credentials_screen.dart';
import 'package:gotogether/features/auth/presentation/widgets/auth_back_button.dart';
import 'package:gotogether/features/auth/presentation/widgets/login_dialogs.dart';
import 'package:gotogether/features/auth/presentation/widgets/otp_dialogs.dart';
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
  Timer? _ticker;
  Timer? _toastTimer;

  /// MSG-04-04: toast đầu màn hình, tự ẩn sau 3 giây.
  String? _toast;

  App04OtpControllerProvider get _provider => app04OtpControllerProvider(widget.args);

  App04OtpController get _controller => ref.read(_provider.notifier);

  @override
  void initState() {
    super.initState();
    // Mục 8 STT 8: đếm ngược từng giây
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _controller.trackView();
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _toastTimer?.cancel();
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
        if (state.restartOnInput) _codeFocus.requestFocus();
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
          context.pushReplacement(Routes.app50ResetPassword, extra: session);
        }
      case OtpResent(:final email):
        // A1 bước 2: xóa các ô, toast MSG-04-04
        _code.clear();
        _codeFocus.requestFocus();
        _showToast(fillMsgParams(msgCatalog[MsgCode.MSG_04_04]!.body, {'email': email}));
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

  void _showToast(String message) {
    _toastTimer?.cancel();
    setState(() => _toast = message);
    _toastTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _toast = null);
    });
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
      context.go(Routes.app48ForgotPassword, extra: email);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(_provider);
    final c = context.gt;
    final busy = state.isVerifying || state.isResending;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave(); // AC-06
      },
      child: Scaffold(
        backgroundColor: c.surfacePage,
        body: SafeArea(
          child: Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(GtSpace.s5, GtSpace.s2, GtSpace.s5, GtSpace.s5),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: AuthBackButton(onPressed: _leave),
                    ),
                    const SizedBox(height: GtSpace.s4),
                    _OtpHeader(
                      flow: widget.args.flow,
                      email: state.email,
                      onChangeEmail: widget.args.canChangeEmail ? _leave : null,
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
                    _StatusLine(state: state, onResend: busy ? null : _resend),
                    const SizedBox(height: GtSpace.s8),
                    _SpamHint(ttlMinutes: state.codeTtlMinutes),
                  ],
                ),
              ),
              if (state.banner != null)
                Positioned(
                  top: GtSpace.s2,
                  left: GtSpace.s4,
                  right: GtSpace.s4,
                  child: _errorBanner(
                    state.banner == OtpBanner.network ? MsgCode.MSG_47_01 : MsgCode.MSG_47_08,
                  ),
                )
              else if (_toast != null)
                Positioned(
                  top: GtSpace.s2,
                  left: GtSpace.s4,
                  right: GtSpace.s4,
                  child: Semantics(
                    liveRegion: true,
                    child: GtBanner(message: _toast!, tone: GtTone.success, icon: GtIconName.mail),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// E8: banner đầu màn hình, đóng được, không khóa app (QĐ-22).
  Widget _errorBanner(String msgCode) {
    final msg = msgCatalog[msgCode]!;
    return GtNetworkBanner(
      title: msg.title,
      message: msg.body,
      onRetry: _retryFromBanner,
      onDismiss: _controller.dismissBanner,
    );
  }
}

/// STT 2, 3, 4, 5: nhãn luồng, tiêu đề, mô tả kèm email, "Đổi email".
class _OtpHeader extends StatelessWidget {
  const _OtpHeader({required this.flow, required this.email, required this.onChangeEmail});

  final OtpFlow flow;
  final String email;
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
            if (onChangeEmail != null) _TextAction(label: 'Đổi email', onTap: onChangeEmail),
          ],
        ),
      ],
    );
  }
}

/// STT 7, 8, 10: đang kiểm tra / dòng lỗi (đã hiện trong ô mã) / đếm ngược / nút "Gửi lại mã".
class _StatusLine extends StatelessWidget {
  const _StatusLine({required this.state, required this.onResend});

  final App04OtpState state;
  final VoidCallback? onResend;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    if (state.isVerifying) {
      // STT 10
      return Semantics(
        liveRegion: true,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GtLoadingDots(color: c.actionText),
            const SizedBox(width: GtSpace.s2),
            Text('Đang kiểm tra mã…', style: GtTextStyles.bodyMd.copyWith(color: c.textSecondary)),
          ],
        ),
      );
    }
    final remaining = state.resendAt.difference(DateTime.now());
    final canResend = state.resendUnlocked || remaining <= Duration.zero;
    if (state.isResending || canResend) {
      // A1 bước 1, E2, E3: nút chữ "Gửi lại mã"
      return Center(
        child: state.isResending
            ? SizedBox(
                height: GtSize.touchMin,
                child: Center(child: GtLoadingDots(color: c.actionText)),
              )
            : _TextAction(label: 'Gửi lại mã', onTap: onResend),
      );
    }
    // STT 7: dòng báo lỗi thay chỗ dòng đếm ngược
    if (state.error != null) return const SizedBox.shrink();
    final seconds = (remaining.inMilliseconds / 1000).ceil();
    final text = 'Gửi lại mã sau ${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
    return SizedBox(
      height: GtSize.touchMin,
      child: Center(
        child: Text(text, style: GtTextStyles.bodyMd.copyWith(color: c.textSecondary)),
      ),
    );
  }
}

/// STT 9: gợi ý khi không nhận được mã; thời hạn mã theo ADM-22.
class _SpamHint extends StatelessWidget {
  const _SpamHint({required this.ttlMinutes});

  final int ttlMinutes;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return Container(
      padding: const EdgeInsets.all(GtSpace.s4),
      decoration: BoxDecoration(
        color: c.surfaceSunken,
        borderRadius: BorderRadius.circular(GtRadius.md),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GtIcon(GtIconName.mail, color: c.textSecondary),
          const SizedBox(width: GtSpace.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Không nhận được mã?',
                  style: GtTextStyles.labelMd.copyWith(color: c.textPrimary),
                ),
                const SizedBox(height: GtSpace.s1),
                Text(
                  'Kiểm tra thư mục Spam, Quảng cáo hoặc Cập nhật trong hộp thư. '
                  'Mã có hiệu lực $ttlMinutes phút.',
                  style: GtTextStyles.bodySm.copyWith(color: c.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Nút chữ (liên kết) với vùng chạm tối thiểu 48dp.
class _TextAction extends StatelessWidget {
  const _TextAction({required this.label, required this.onTap});

  final String label;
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
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: GtSpace.s1),
            child: Center(
              widthFactor: 1,
              child: Text(
                label,
                style: GtTextStyles.labelMd.copyWith(
                  color: onTap == null ? c.textDisabled : c.actionText,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
