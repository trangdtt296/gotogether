import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Popup MSG-48-07 (E6 của APP-48): chưa gửi được email. Nút [Đóng, Thử lại]; trả `true` khi bấm "Thử lại".
Future<bool> showForgotSendFailedDialog(BuildContext context) async {
  final msg = msgInfo(MsgCode.MSG_48_07);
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

/// Popup MSG-50-05 (E5 của APP-50): phiên đặt lại hết hạn. Chỉ có nút "Gửi lại mã", không đóng được
/// bằng cách chạm ra ngoài (phiên không còn dùng được).
Future<void> showResetSessionExpiredDialog(BuildContext context) async {
  final msg = msgInfo(MsgCode.MSG_50_05);
  await showGtDialog(
    context,
    title: msg.title,
    body: msg.body,
    confirmLabel: msg.buttonLabels.first,
    icon: GtIconName.clock,
    tone: GtTone.warning,
  );
}

/// Popup MSG-50-06 (A1 của APP-50): xác nhận hủy đặt lại mật khẩu. Trả `true` khi bấm "Hủy"; "Ở lại"
/// hoặc nút quay lại của hệ thống thì trả `false`.
Future<bool> showLeaveResetDialog(BuildContext context) async {
  final msg = msgInfo(MsgCode.MSG_50_06);
  final buttons = msg.buttonLabels; // [Ở lại, Hủy]
  // Nút chính là "Ở lại" (giữ nội dung đã nhập); "Hủy" là nút phụ vì làm mất phiên đặt lại
  final stay = await showGtDialog(
    context,
    title: msg.title,
    body: msg.body,
    confirmLabel: buttons.first,
    cancelLabel: buttons.last,
    icon: GtIconName.lock,
    tone: GtTone.warning,
  );
  return stay == false;
}
