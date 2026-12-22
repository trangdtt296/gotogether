import 'package:gotogether/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Tên gợi ý còn trống kèm MSG-52-03 (A1, AC-06): bấm một tên thì điền vào ô. Vùng chạm cao 48.
class UsernameSuggestionChips extends StatelessWidget {
  const UsernameSuggestionChips({super.key, required this.names, required this.onPick});

  final List<String> names;
  final ValueChanged<String>? onPick;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return Wrap(
      spacing: GtSpace.s2,
      children: [
        for (final name in names)
          Semantics(
            button: true,
            label: 'Dùng tên $name',
            excludeSemantics: true,
            child: InkWell(
              onTap: onPick == null ? null : () => onPick!(name),
              borderRadius: BorderRadius.circular(GtRadius.lg),
              child: Container(
                constraints: const BoxConstraints(minHeight: GtSize.touchMin),
                padding: const EdgeInsets.symmetric(horizontal: GtSpace.s4),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: c.actionTint,
                  borderRadius: BorderRadius.circular(GtRadius.lg),
                ),
                child: Text(name, style: GtTextStyles.labelMd.copyWith(color: c.actionText)),
              ),
            ),
          ),
      ],
    );
  }
}
