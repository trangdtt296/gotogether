import 'package:gotogether/design_system/theme/gt_theme.dart';
import 'package:gotogether/design_system/tokens/gt_tokens.g.dart';
import 'package:gotogether/design_system/widgets/gt_icon.dart';
import 'package:material_ui/material_ui.dart';

/// Ô chọn thả xuống dạng viên thuốc: thành phố, mùa (APP-22, APP-27).
class GtDropdown extends StatelessWidget {
  const GtDropdown({
    super.key,
    required this.tooltip,
    required this.selected,
    required this.options,
    required this.onSelected,
  });

  final String tooltip;
  final int? selected;
  final List<({int id, String name})> options;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final name = options.where((o) => o.id == selected).firstOrNull?.name ?? '';
    return PopupMenuButton<int>(
      tooltip: tooltip,
      color: c.surfaceCard,
      position: PopupMenuPosition.under,
      onSelected: onSelected,
      itemBuilder: (_) => [
        for (final o in options) PopupMenuItem(value: o.id, child: Text(o.name)),
      ],
      child: Container(
        constraints: const BoxConstraints(minHeight: GtSize.touchMin),
        padding: const EdgeInsets.symmetric(horizontal: GtSpace.s3),
        decoration: BoxDecoration(
          color: c.surfaceCard,
          borderRadius: BorderRadius.circular(GtRadius.pill),
          border: Border.all(color: c.borderHairline, width: 1.5),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GtTextStyles.labelMd.copyWith(color: c.textPrimary),
              ),
            ),
            RotatedBox(
              quarterTurns: 1,
              child: GtIcon(GtIconName.chevronRight, size: GtSize.iconSm, color: c.textPrimary),
            ),
          ],
        ),
      ),
    );
  }
}
