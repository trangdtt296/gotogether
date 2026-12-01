import 'package:gotogether/design_system/tokens/gt_colors.dart';
import 'package:gotogether/design_system/tokens/gt_radius.dart';
import 'package:gotogether/design_system/widgets/gt_button.dart';
import 'package:material_ui/material_ui.dart';

/// Hộp thoại chuẩn (class dlg của wireframe): icon tròn, tiêu đề, nội dung, 1–2 nút.
Future<bool?> showGtDialog(
  BuildContext context, {
  required String title,
  required String body,
  required String confirmLabel,
  String? cancelLabel,
  IconData icon = Icons.info_outline_rounded,
}) {
  return showDialog<bool>(
    context: context,
    builder: (context) => Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(GtRadius.dialog)),
      backgroundColor: GtColors.paper,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: GtColors.dialogIconBg,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: GtColors.red, size: 32),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            Text(
              body,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: GtColors.sub,
              ),
            ),
            const SizedBox(height: 24),
            GtButton(label: confirmLabel, onPressed: () => Navigator.of(context).pop(true)),
            if (cancelLabel != null) ...[
              const SizedBox(height: 12),
              GtButton.secondary(
                label: cancelLabel,
                onPressed: () => Navigator.of(context).pop(false),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}
