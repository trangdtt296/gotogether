import 'dart:async';

import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/time/vn_time.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/auth/data/social_sign_in.dart';
import 'package:gotogether/features/auth/domain/login_models.dart';
import 'package:gotogether/features/legal/domain/legal_document.dart';
import 'package:gotogether/features/legal/presentation/open_legal_document.dart';
import 'package:material_ui/material_ui.dart';

/// Popup MSG-01-05, MSG-03-07, MSG-03-11 (một nút "Đã hiểu").
Future<void> showLoginErrorDialog(
  BuildContext context,
  String msgCode, {
  SocialProvider? provider,
}) async {
  final msg = msgInfo(msgCode);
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
    confirmLabel: msg.buttonLabels.first,
    icon: msgCode == MsgCode.MSG_03_07 ? GtIconName.warning : GtIconName.lock,
    tone: GtTone.danger,
  );
}

/// Popup MSG-03-04 (E3). Trả `true` khi người dùng bấm "Quên mật khẩu?".
Future<bool> showPasswordLockedDialog(BuildContext context, Map<String, dynamic> params) async {
  final msg = msgInfo(MsgCode.MSG_03_04);
  final buttons = msg.buttonLabels; // [Quên mật khẩu?, Đã hiểu]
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
  final msg = msgInfo(MsgCode.MSG_03_12);
  final buttons = msg.buttonLabels; // [Để sau, Khôi phục tài khoản]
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

String _formatDate(DateTime? date) => date == null ? '' : formatDayMonthYear(date.toLocal());

/// Bảng đồng ý điều khoản MSG-03-13 (A10, BR-10, STT 15). Trả danh sách văn bản đã đồng ý, hoặc
/// `null` khi người dùng đóng bảng (không tạo tài khoản).
///
/// Khi điều khoản đổi (APP-07 A8) truyền [updateNotice]: bảng không đóng được, có thêm nút
/// "Đăng xuất" (trả `null`).
Future<List<ConsentDocument>?> showConsentSheet(
  BuildContext context,
  List<ConsentDocument> documents, {
  String? updateNotice,
}) {
  final msg = msgInfo(MsgCode.MSG_03_13);
  return showGtBottomSheet<List<ConsentDocument>>(
    context,
    title: msg.title,
    dismissible: updateNotice == null,
    builder: (_) => _ConsentSheetBody(documents: documents, updateNotice: updateNotice),
  );
}

class _ConsentSheetBody extends StatefulWidget {
  const _ConsentSheetBody({required this.documents, this.updateNotice});

  final List<ConsentDocument> documents;
  final String? updateNotice;

  @override
  State<_ConsentSheetBody> createState() => _ConsentSheetBodyState();
}

class _ConsentSheetBodyState extends State<_ConsentSheetBody> {
  // BR-10: 2 ô tích, không ô nào chọn sẵn
  bool _terms = false;
  bool _sensitive = false;

  // AC-08: cụm gạch chân mở trang web của văn bản bằng trình duyệt trong app, không đổi trạng thái
  // tích (thay QĐ-73, docs/ba-notes.md)
  void _open(LegalDocumentType type) => unawaited(openLegalDocument(context, type));

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    // Sheet dùng chung không có lề (dành cho danh sách tràn ngang) nên nội dung form tự thêm lề,
    // thẳng hàng với tiêu đề sheet, chừa khoảng dưới nút để không sát thanh điều hướng.
    return Padding(
      padding: const EdgeInsets.fromLTRB(GtSpace.s4, 0, GtSpace.s4, GtSpace.s5),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Bạn đọc và đồng ý các điều khoản dưới đây để dùng GoTogether.',
            style: GtTextStyles.bodyMd.copyWith(color: c.textSecondary),
          ),
          if (widget.updateNotice case final notice?) ...[
            const SizedBox(height: GtSpace.s3),
            GtBanner(message: notice),
          ],
          const SizedBox(height: GtSpace.s4),
          GtCheckbox(
            value: _terms,
            onChanged: (v) => setState(() => _terms = v),
            label: GtLinkedText(
              parts: [
                const GtTextPart('Tôi đồng ý với '),
                GtTextPart.link('Điều khoản sử dụng', () => _open(LegalDocumentType.termsPrivacy)),
                const GtTextPart(' và '),
                GtTextPart.link(
                  'Chính sách quyền riêng tư',
                  () => _open(LegalDocumentType.termsPrivacy),
                ),
                const GtTextPart('.'),
              ],
            ),
          ),
          const SizedBox(height: GtSpace.s3),
          GtCheckbox(
            value: _sensitive,
            onChanged: (v) => setState(() => _sensitive = v),
            label: GtLinkedText(
              parts: [
                const GtTextPart(
                  'Tôi đồng ý cho GoTogether xử lý vị trí GPS khi check-in và ảnh có khuôn mặt (',
                ),
                GtTextPart.link(
                  'Chính sách dữ liệu nhạy cảm',
                  () => _open(LegalDocumentType.sensitiveData),
                ),
                const GtTextPart(').'),
              ],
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
          if (widget.updateNotice != null) ...[
            const SizedBox(height: GtSpace.s2),
            Center(
              child: GtButton.ghost(
                label: 'Đăng xuất',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
