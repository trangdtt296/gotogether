import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Tách cột "Nút" của bảng Thông báo ("A, B") thành từng nhãn.
List<String> _buttons(MsgInfo msg) =>
    msg.buttons.split(',').map((b) => b.trim()).where((b) => b.isNotEmpty).toList();

/// Popup MSG-52-09 (E7): phiên đăng ký hết hạn. Chỉ có nút "Đăng ký lại", không đóng được bằng cách
/// chạm ra ngoài (phiên không còn dùng được).
Future<void> showRegisterSessionExpiredDialog(BuildContext context) async {
  final msg = msgCatalog[MsgCode.MSG_52_09]!;
  await showGtDialog(
    context,
    title: msg.title,
    body: msg.body,
    confirmLabel: _buttons(msg).first,
    icon: GtIconName.clock,
    tone: GtTone.warning,
  );
}

/// Popup MSG-52-10 (A2): xác nhận thoát đăng ký. Trả `true` khi bấm "Thoát"; "Ở lại" hoặc nút
/// quay lại của hệ thống thì trả `false`.
Future<bool> showLeaveRegisterDialog(BuildContext context) async {
  final msg = msgCatalog[MsgCode.MSG_52_10]!;
  final buttons = _buttons(msg); // [Ở lại, Thoát]
  // Nút chính là "Ở lại" (hành động an toàn); "Thoát" là nút phụ vì làm mất phiên xác thực email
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
