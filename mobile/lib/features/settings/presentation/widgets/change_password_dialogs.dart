import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Popup MSG-51-04 (E3 của APP-51): tạm khóa đổi mật khẩu. Trả `true` khi bấm "Quên mật khẩu?".
Future<bool> showChangePasswordLockedDialog(
  BuildContext context,
  Map<String, dynamic> params,
) async {
  final msg = msgInfo(MsgCode.MSG_51_04);
  final buttons = msg.buttonLabels; // [Quên mật khẩu?, Đã hiểu]
  final understood = await showGtDialog(
    context,
    title: msg.title,
    body: fillMsgParams(msg.body, params),
    confirmLabel: buttons.last,
    cancelLabel: buttons.first,
    icon: GtIconName.lock,
    tone: GtTone.danger,
  );
  return understood == false;
}

/// Popup MSG-51-08 (A2 của APP-51): bỏ đổi mật khẩu. Trả `true` khi bấm "Bỏ".
Future<bool> showLeaveChangePasswordDialog(BuildContext context) async {
  final msg = msgInfo(MsgCode.MSG_51_08);
  final buttons = msg.buttonLabels; // [Ở lại, Bỏ]
  final stay = await showGtDialog(
    context,
    title: msg.title,
    body: msg.body,
    confirmLabel: buttons.first,
    cancelLabel: buttons.last,
    icon: GtIconName.warning,
    tone: GtTone.warning,
  );
  return stay == false;
}
