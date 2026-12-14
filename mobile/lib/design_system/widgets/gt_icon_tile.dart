import 'package:gotogether/design_system/tokens/gt_tokens.g.dart';
import 'package:gotogether/design_system/widgets/gt_icon.dart';
import 'package:material_ui/material_ui.dart';

/// Icon của một mục: ô vuông bo góc nền nhạt, cùng cỡ với khung bên trái của GtListTile.
class GtIconTile extends StatelessWidget {
  const GtIconTile({super.key, required this.icon, required this.color, required this.background});

  final GtIconName icon;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: GtSize.avatar,
      height: GtSize.avatar,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(GtRadius.md),
      ),
      child: GtIcon(icon, size: GtSize.iconSm, color: color),
    );
  }
}
