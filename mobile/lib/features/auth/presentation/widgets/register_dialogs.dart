import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Lựa chọn ở popup MSG-49-06.
enum EmailExistsChoice { forgotPassword, login }

/// Popup MSG-49-06 (E5). `null` khi đóng bằng nút quay lại của hệ thống.
Future<EmailExistsChoice?> showEmailExistsDialog(BuildContext context) async {
  final msg = msgInfo(MsgCode.MSG_49_06);
  final buttons = msg.buttonLabels; // [Quên mật khẩu?, Đăng nhập]
  final login = await showGtDialog(
    context,
    title: msg.title,
    body: msg.body,
    confirmLabel: buttons.last,
    cancelLabel: buttons.first,
    icon: GtIconName.mail,
    tone: GtTone.danger,
  );
  return switch (login) {
    true => EmailExistsChoice.login,
    false => EmailExistsChoice.forgotPassword,
    null => null,
  };
}

/// Popup MSG-49-13 (E12). Trả `true` khi bấm "Đăng nhập để khôi phục".
Future<bool> showPendingDeletionDialog(BuildContext context, Map<String, dynamic> params) async {
  final msg = msgInfo(MsgCode.MSG_49_13);
  final buttons = msg.buttonLabels; // [Đã hiểu, Đăng nhập để khôi phục]
  final restore = await showGtDialog(
    context,
    title: msg.title,
    body: fillMsgParams(msg.body, params),
    confirmLabel: buttons.last,
    cancelLabel: buttons.first,
    icon: GtIconName.clock,
    tone: GtTone.warning,
  );
  return restore ?? false;
}

/// Popup MSG-49-11 (E9). Nút [Đóng, Thử lại]; trả `true` khi bấm "Thử lại".
Future<bool> showSendFailedDialog(BuildContext context) async {
  final msg = msgInfo(MsgCode.MSG_49_11);
  final retry = await showGtDialog(
    context,
    title: msg.title,
    body: msg.body,
    confirmLabel: msg.buttonLabels.last,
    cancelLabel: msg.buttonLabels.first,
    icon: GtIconName.mail,
    tone: GtTone.warning,
    barrierDismissible: true,
  );
  return retry ?? false;
}
