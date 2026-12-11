import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/settings/domain/account_models.dart';
import 'package:gotogether/features/settings/presentation/controllers/app42_delete_account_controller.dart';
import 'package:gotogether/features/system_status/presentation/controllers/system_overlay_controller.dart';
import 'package:material_ui/material_ui.dart';

/// Bảng xác thực lại MSG-42-11 (APP-42 STT 12, BR-10). Trả `true` khi đã yêu cầu xóa thành công.
Future<bool> showDeleteAccountSheet(BuildContext context, AccountSummary account) async {
  final msg = msgInfo(MsgCode.MSG_42_11);
  final deleted = await showGtBottomSheet<bool>(
    context,
    title: msg.title,
    builder: (_) => _DeleteAccountSheet(account: account),
  );
  return deleted ?? false;
}

class _DeleteAccountSheet extends ConsumerStatefulWidget {
  const _DeleteAccountSheet({required this.account});

  final AccountSummary account;

  @override
  ConsumerState<_DeleteAccountSheet> createState() => _DeleteAccountSheetState();
}

class _DeleteAccountSheetState extends ConsumerState<_DeleteAccountSheet> {
  final _password = TextEditingController();
  final _code = TextEditingController();
  Timer? _ticker;

  bool get _usesPassword => widget.account.hasPassword;

  App42DeleteAccountController get _controller =>
      ref.read(app42DeleteAccountControllerProvider.notifier);

  @override
  void initState() {
    super.initState();
    // Đếm ngược "Gửi lại mã"
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && !_usesPassword) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _password.dispose();
    _code.dispose();
    super.dispose();
  }

  /// MSG-42-11: câu cho tài khoản có mật khẩu, và câu trong ngoặc cho tài khoản chưa có mật khẩu.
  (String password, String code) _bodies() {
    final body = msgInfo(MsgCode.MSG_42_11).body;
    final cut = body.indexOf(' (');
    final passwordText = cut < 0 ? body : body.substring(0, cut);
    final quoted = RegExp('“(.+?)”').firstMatch(body)?.group(1) ?? '';
    return (passwordText, fillMsgParams(quoted, {'email': widget.account.email ?? ''}));
  }

  Future<void> _sendCode() async {
    final result = await _controller.sendCode();
    if (!mounted) return;
    if (result is DeleteAccountDialog) {
      final msg = msgInfo(result.msgCode);
      await showGtDialog(
        context,
        title: msg.title,
        body: msg.body,
        confirmLabel: msg.buttonLabels.isEmpty ? 'Đã hiểu' : msg.buttonLabels.first,
        icon: GtIconName.mail,
        tone: GtTone.danger,
      );
    }
  }

  // AC-12
  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final result = _usesPassword
        ? await _controller.submit(password: _password.text)
        : await _controller.submit(code: _code.text);
    if (!mounted) return;
    switch (result) {
      case DeleteAccountDone():
        Navigator.of(context).pop(true);
      case DeleteAccountLocked(:final params):
        final msg = msgInfo(MsgCode.MSG_51_04);
        await showGtDialog(
          context,
          title: msg.title,
          body: fillMsgParams(msg.body, params),
          confirmLabel: msg.buttonLabels.last,
          icon: GtIconName.lock,
          tone: GtTone.danger,
        );
        if (mounted) Navigator.of(context).pop(false);
      case DeleteAccountDialog():
      case DeleteAccountNoEffect():
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(app42DeleteAccountControllerProvider);
    // E1, E2: banner đầu màn hình, người dùng bấm lại nút để thử lại
    ref.listenErrorBanner(
      app42DeleteAccountControllerProvider.select((s) => s.banner),
      onRetry: () async {},
    );
    final c = context.gt;
    final (passwordText, codeText) = _bodies();
    final buttons = msgInfo(MsgCode.MSG_42_11).buttonLabels; // [Hủy, Xác nhận xóa]
    final busy = state.submitting || state.sending;
    final canSubmit = _usesPassword
        ? _password.text.isNotEmpty
        : state.codeSent && _code.text.length == 6;

    final resendAt = state.resendAvailableAt;
    final waitSeconds = resendAt == null
        ? 0
        : resendAt.difference(DateTime.now()).inSeconds.clamp(0, 3600);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        GtSpace.s4,
        0,
        GtSpace.s4,
        GtSpace.s4 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_usesPassword) ...[
            Text(passwordText, style: GtTextStyles.bodyMd.copyWith(color: c.textSecondary)),
            const SizedBox(height: GtSpace.s4),
            GtTextField(
              label: 'Mật khẩu hiện tại',
              controller: _password,
              isPassword: true,
              autofillHints: const [AutofillHints.password],
              textInputAction: TextInputAction.done,
              errorText: state.error,
              enabled: !busy,
              onChanged: (_) => setState(_controller.clearError),
              onSubmitted: (_) => canSubmit ? unawaited(_submit()) : null,
            ),
          ] else if (!state.codeSent) ...[
            Text(
              'Bấm “Gửi mã” để nhận mã 6 số qua email ${widget.account.email ?? ''}.',
              style: GtTextStyles.bodyMd.copyWith(color: c.textSecondary),
            ),
            if (state.error != null) ...[
              const SizedBox(height: GtSpace.s2),
              Text(state.error!, style: GtTextStyles.bodySm.copyWith(color: c.dangerText)),
            ],
            const SizedBox(height: GtSpace.s4),
            GtButton.secondary(
              label: 'Gửi mã',
              isLoading: state.sending,
              onPressed: busy ? null : () => unawaited(_sendCode()),
            ),
          ] else ...[
            Text(codeText, style: GtTextStyles.bodyMd.copyWith(color: c.textSecondary)),
            const SizedBox(height: GtSpace.s4),
            GtOtpField(
              controller: _code,
              errorText: state.error,
              enabled: !busy,
              onChanged: (_) => setState(_controller.clearError),
              onCompleted: (_) => unawaited(_submit()),
            ),
            Align(
              child: GtButton.ghost(
                label: waitSeconds > 0 ? 'Gửi lại mã sau ${waitSeconds}s' : 'Gửi lại mã',
                isLoading: state.sending,
                onPressed: busy || waitSeconds > 0 ? null : () => unawaited(_sendCode()),
              ),
            ),
          ],
          const SizedBox(height: GtSpace.s5),
          Row(
            children: [
              Expanded(
                child: GtButton.secondary(
                  label: buttons.first,
                  onPressed: state.submitting ? null : () => Navigator.of(context).pop(false),
                ),
              ),
              const SizedBox(width: GtSpace.s3),
              Expanded(
                child: GtButton.destructive(
                  label: buttons.last,
                  isLoading: state.submitting,
                  onPressed: canSubmit && !busy ? () => unawaited(_submit()) : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
