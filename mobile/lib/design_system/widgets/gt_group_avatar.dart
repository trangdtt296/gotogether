import 'package:gotogether/design_system/theme/gt_theme.dart';
import 'package:gotogether/design_system/tokens/gt_tokens.g.dart';
import 'package:gotogether/design_system/widgets/gt_icon.dart';
import 'package:material_ui/material_ui.dart';

/// Ảnh nhóm (APP-07 BR-12, APP-11): bo góc; chưa có ảnh thì biểu tượng nhóm trên nền màu của nhóm.
class GtGroupAvatar extends StatelessWidget {
  const GtGroupAvatar({super.key, this.url, this.size = 44});

  final String? url;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final image = url;
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.3),
      child: SizedBox.square(
        dimension: size,
        child: image == null
            ? ColoredBox(
                color: c.action,
                child: Center(
                  child: GtIcon(GtIconName.group, size: size / 2, color: c.textOnBrand),
                ),
              )
            : Image.network(
                image,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => ColoredBox(color: c.surfaceSunken),
              ),
      ),
    );
  }
}
