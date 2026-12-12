import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Popup MSG-04-09 (E7 của APP-04). Nút [Đóng, Thử lại]; trả `true` khi bấm "Thử lại".
Future<bool> showOtpSendFailedDialog(BuildContext context) async {
  final msg = msgInfo(MsgCode.MSG_04_09);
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
