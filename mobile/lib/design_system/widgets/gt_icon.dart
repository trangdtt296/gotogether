import 'package:flutter_svg/flutter_svg.dart';
import 'package:gotogether/design_system/theme/gt_theme.dart';
import 'package:gotogether/design_system/tokens/gt_tokens.g.dart';
import 'package:material_ui/material_ui.dart';

/// Icon của bộ GoTogether (lưới 24, nét 2px). Cỡ chỉ dùng GtSize.iconSm 20 / icon 24 / iconLg 32.
/// Màu mặc định lấy từ IconTheme (giống Icon của Flutter), rồi tới text-primary.
/// [semanticLabel] null = icon trang trí, trình đọc màn hình bỏ qua.
class GtIcon extends StatelessWidget {
  const GtIcon(this.name, {super.key, this.size = GtSize.icon, this.color, this.semanticLabel});

  final GtIconName name;
  final double size;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final tint = color ?? IconTheme.of(context).color ?? context.gt.textPrimary;
    final svg = SvgPicture.asset(
      name.asset,
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(tint, BlendMode.srcIn),
      excludeFromSemantics: true,
    );
    if (semanticLabel == null) return ExcludeSemantics(child: svg);
    return Semantics(label: semanticLabel, image: true, child: svg);
  }
}
