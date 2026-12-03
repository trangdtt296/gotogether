import 'package:flutter/gestures.dart';
import 'package:gotogether/core/error/app_failure.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/auth/data/social_sign_in.dart';
import 'package:gotogether/features/auth/domain/login_models.dart';
import 'package:gotogether/features/legal/domain/legal_document.dart';
import 'package:gotogether/features/legal/presentation/screens/legal_document_screen.dart';
import 'package:material_ui/material_ui.dart';

/// Tách cột "Nút" của bảng Thông báo ("A, B") thành từng nhãn.
List<String> _buttons(MsgInfo msg) =>
    msg.buttons.split(',').map((b) => b.trim()).where((b) => b.isNotEmpty).toList();

/// Popup MSG-01-05, MSG-03-07, MSG-03-11 (một nút "Đã hiểu").
Future<void> showLoginErrorDialog(
  BuildContext context,
  String msgCode, {
  SocialProvider? provider,
}) async {
  final msg = msgCatalog[msgCode]!;
  var title = msg.title;
  var body = msg.body;
  if (msgCode == MsgCode.MSG_03_07 && provider == SocialProvider.apple) {
    // A9 bước 4: nội dung đổi "Google" thành "Apple"
    title = title.replaceAll('Google', 'Apple');
    body = body.replaceAll('Google', 'Apple');
  }
  await showGtDialog(
    context,
    title: title,
    body: body,
    confirmLabel: _buttons(msg).first,
    icon: msgCode == MsgCode.MSG_03_07 ? GtIconName.warning : GtIconName.lock,
    tone: GtTone.danger,
  );
}

/// Popup MSG-03-04 (E3). Trả `true` khi người dùng bấm "Quên mật khẩu?".
Future<bool> showPasswordLockedDialog(BuildContext context, Map<String, dynamic> params) async {
  final msg = msgCatalog[MsgCode.MSG_03_04]!;
  final buttons = _buttons(msg); // [Quên mật khẩu?, Đã hiểu]
  final understood = await showGtDialog(
    context,
    title: msg.title,
    body: fillMsgParams(msg.body, params),
    confirmLabel: buttons.last,
    cancelLabel: buttons.first,
    icon: GtIconName.lock,
    tone: GtTone.warning,
  );
  return understood == false;
}

/// Popup MSG-03-12 (A8). Trả `true` khi bấm "Khôi phục tài khoản", `false` khi "Để sau".
Future<bool> showRestoreAccountDialog(BuildContext context, DateTime? purgeAfter) async {
  final msg = msgCatalog[MsgCode.MSG_03_12]!;
  final buttons = _buttons(msg); // [Để sau, Khôi phục tài khoản]
  final restore = await showGtDialog(
    context,
    title: msg.title,
    body: fillMsgParams(msg.body, {'ngày': _formatDate(purgeAfter)}),
    confirmLabel: buttons.last,
    cancelLabel: buttons.first,
    icon: GtIconName.warning,
    tone: GtTone.warning,
  );
  return restore ?? false;
}

String _formatDate(DateTime? date) {
  if (date == null) return '';
  final d = date.toLocal();
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(d.day)}/${two(d.month)}/${d.year}';
}

/// Bảng đồng ý điều khoản MSG-03-13 (A10, BR-10, STT 15). Trả danh sách văn bản đã đồng ý, hoặc
/// `null` khi người dùng đóng bảng (không tạo tài khoản).
Future<List<ConsentDocument>?> showConsentSheet(
  BuildContext context,
  List<ConsentDocument> documents,
) {
  final msg = msgCatalog[MsgCode.MSG_03_13]!;
  return showGtBottomSheet<List<ConsentDocument>>(
    context,
    title: msg.title,
    builder: (_) => _ConsentSheetBody(documents: documents),
  );
}

class _ConsentSheetBody extends StatefulWidget {
  const _ConsentSheetBody({required this.documents});

  final List<ConsentDocument> documents;

  @override
  State<_ConsentSheetBody> createState() => _ConsentSheetBodyState();
}

class _ConsentSheetBodyState extends State<_ConsentSheetBody> {
  // BR-10: 2 ô tích, không ô nào chọn sẵn
  bool _terms = false;
  bool _sensitive = false;

  // AC-08: cụm gạch chân mở văn bản trong app, không đổi trạng thái tích (QĐ-73)
  late final _openTerms = TapGestureRecognizer()
    ..onTap = () => openLegalDocument(context, LegalDocumentType.termsPrivacy);
  late final _openSensitive = TapGestureRecognizer()
    ..onTap = () => openLegalDocument(context, LegalDocumentType.sensitiveData);

  @override
  void dispose() {
    _openTerms.dispose();
    _openSensitive.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final label = GtTextStyles.bodySm.copyWith(color: c.textPrimary);
    final link = label.copyWith(fontWeight: FontWeight.w800, decoration: TextDecoration.underline);
    // Sheet dùng chung không có lề (dành cho danh sách tràn ngang) nên nội dung form tự thêm lề,
    // thẳng hàng với tiêu đề sheet, chừa khoảng dưới nút để không sát thanh điều hướng.
    return Padding(
      padding: const EdgeInsets.fromLTRB(GtSpace.s4, 0, GtSpace.s4, GtSpace.s5),
      child: _content(c, label, link),
    );
  }

  Widget _content(GtColors c, TextStyle label, TextStyle link) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Bạn đọc và đồng ý các điều khoản dưới đây để dùng GoTogether.',
          style: GtTextStyles.bodyMd.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: GtSpace.s4),
        GtCheckbox(
          value: _terms,
          onChanged: (v) => setState(() => _terms = v),
          label: Text.rich(
            TextSpan(
              style: label,
              children: [
                const TextSpan(text: 'Tôi đồng ý với '),
                TextSpan(text: 'Điều khoản sử dụng', style: link, recognizer: _openTerms),
                const TextSpan(text: ' và '),
                TextSpan(text: 'Chính sách quyền riêng tư', style: link, recognizer: _openTerms),
                const TextSpan(text: '.'),
              ],
            ),
          ),
        ),
        const SizedBox(height: GtSpace.s3),
        GtCheckbox(
          value: _sensitive,
          onChanged: (v) => setState(() => _sensitive = v),
          label: Text.rich(
            TextSpan(
              style: label,
              children: [
                const TextSpan(
                  text: 'Tôi đồng ý cho GoTogether xử lý vị trí GPS khi check-in và ảnh có khuôn mặt (',
                ),
                TextSpan(
                  text: 'Chính sách dữ liệu nhạy cảm',
                  style: link,
                  recognizer: _openSensitive,
                ),
                const TextSpan(text: ').'),
              ],
            ),
          ),
        ),
        const SizedBox(height: GtSpace.s5),
        GtButton(
          label: 'Đồng ý và tiếp tục',
          // AC-12: chỉ bấm được khi đã tích đủ 2 ô
          onPressed: _terms && _sensitive
              ? () => Navigator.of(context).pop(widget.documents)
              : null,
        ),
      ],
    );
  }
}
