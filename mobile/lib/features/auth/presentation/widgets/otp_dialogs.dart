import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Popup MSG-04-09 (E7 của APP-04). Trả `true` khi bấm "Thử lại".
Future<bool> showOtpSendFailedDialog(BuildContext context) async {
  final msg = msgCatalog[MsgCode.MSG_04_09]!;
  final retry = await showGtDialog(
    context,
    title: msg.title,
    body: msg.body,
    confirmLabel: msg.buttons.split(',').first.trim(),
    icon: GtIconName.mail,
    tone: GtTone.warning,
    barrierDismissible: true,
  );
  return retry ?? false;
}
