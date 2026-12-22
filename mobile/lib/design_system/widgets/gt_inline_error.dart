import 'package:gotogether/design_system/theme/gt_theme.dart';
import 'package:gotogether/design_system/tokens/gt_tokens.g.dart';
import 'package:gotogether/design_system/widgets/gt_icon.dart';
import 'package:material_ui/material_ui.dart';

/// Dòng báo lỗi có icon, cùng kiểu dòng báo lỗi dưới ô nhập; dùng cho lỗi không gắn với một ô
/// (vd phía trên nút gửi). Trình đọc màn hình đọc ngay khi dòng xuất hiện.
class GtInlineError extends StatelessWidget {
  const GtInlineError({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return Semantics(
      liveRegion: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: GtIcon(GtIconName.warning, size: GtSize.iconSm, color: c.dangerText),
          ),
          const SizedBox(width: GtSpace.s2),
          Expanded(
            child: Text(message, style: GtTextStyles.bodySm.copyWith(color: c.dangerText)),
          ),
        ],
      ),
    );
  }
}
