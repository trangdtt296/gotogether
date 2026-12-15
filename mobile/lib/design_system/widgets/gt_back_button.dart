import 'package:gotogether/design_system/theme/gt_theme.dart';
import 'package:gotogether/design_system/tokens/gt_tokens.g.dart';
import 'package:gotogether/design_system/widgets/gt_icon.dart';
import 'package:material_ui/material_ui.dart';

/// Nút quay lại duy nhất của app (design system · BackButton): tròn 44, nền trắng, viền mảnh,
/// mũi tên trái. Dùng ở đầu mọi màn hình, kể cả AppBar, màn đăng nhập / đăng ký và bản đồ.
class GtBackButton extends StatelessWidget {
  const GtBackButton({super.key, required this.onPressed});

  /// null thì nút bị khóa (vd đang gửi dữ liệu).
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final enabled = onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: 'Quay lại',
      excludeSemantics: true,
      child: Material(
        color: c.surfaceCard,
        shape: CircleBorder(side: BorderSide(color: c.borderHairline, width: 1.5)),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox.square(
            dimension: GtSize.touchMin,
            child: Center(
              child: GtIcon(GtIconName.arrowLeft, color: enabled ? c.textPrimary : c.textDisabled),
            ),
          ),
        ),
      ),
    );
  }
}
