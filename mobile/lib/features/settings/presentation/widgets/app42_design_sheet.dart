/// Bảng chọn bộ giao diện (APP-42 A11, BR-14).
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gotogether/core/design/app_design.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Bấm một bộ là đổi ngay, bảng vẫn mở để thử bộ khác; vuốt xuống hoặc bấm ra ngoài để đóng.
Future<void> showDesignSheet(BuildContext context) =>
    showGtBottomSheet<void>(context, title: 'Giao diện', builder: (_) => const _DesignOptions());

class _DesignOptions extends ConsumerWidget {
  const _DesignOptions();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(appDesignProvider);
    return Padding(
      padding: const EdgeInsets.fromLTRB(GtSpace.s4, 0, GtSpace.s4, GtSpace.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Chọn bộ màu bạn thích. Lựa chọn được nhớ trên máy này.',
            style: GtTextStyles.bodySm.copyWith(color: context.gt.textSecondary),
          ),
          for (final (label, brightness) in const [
            ('Nền sáng', Brightness.light),
            ('Nền tối', Brightness.dark),
          ]) ...[
            const SizedBox(height: GtSpace.s4),
            Semantics(
              header: true,
              child: Text(
                label,
                style: GtTextStyles.labelMd.copyWith(color: context.gt.textSecondary),
              ),
            ),
            for (final design in GtDesign.values.where((d) => d.brightness == brightness)) ...[
              const SizedBox(height: GtSpace.s2),
              _DesignOption(
                design: design,
                selected: design == current,
                onTap: () => unawaited(ref.read(appDesignProvider.notifier).choose(design)),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _DesignOption extends StatelessWidget {
  const _DesignOption({required this.design, required this.selected, required this.onTap});

  final GtDesign design;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return Semantics(
      container: true,
      button: true,
      inMutuallyExclusiveGroup: true,
      checked: selected,
      label: '${design.label}. ${design.description}',
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: selected ? c.actionTint : c.surfaceCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(GtRadius.md),
          side: BorderSide(color: selected ? c.action : c.borderDefault, width: 2),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(GtSpace.s3),
            child: Row(
              children: [
                _Preview(design.colors),
                const SizedBox(width: GtSpace.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        design.label,
                        style: GtTextStyles.labelLg.copyWith(color: c.textPrimary),
                      ),
                      Text(
                        design.description,
                        style: GtTextStyles.bodySm.copyWith(color: c.textSecondary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: GtSpace.s2),
                // Giữ chỗ dấu ✓ để chữ không xê dịch khi đổi lựa chọn
                SizedBox.square(
                  dimension: GtSize.iconSm,
                  child: selected
                      ? GtIcon(GtIconName.check, size: GtSize.iconSm, color: c.actionText)
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Màn hình thu nhỏ vẽ bằng màu của chính bộ đó, không theo bộ đang dùng.
class _Preview extends StatelessWidget {
  const _Preview(this.colors);

  final GtColors colors;

  @override
  Widget build(BuildContext context) {
    Widget bar(Color color, double width, double height) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(GtRadius.pill)),
    );
    return Container(
      width: 56,
      height: 72,
      padding: const EdgeInsets.all(GtSpace.s2),
      decoration: BoxDecoration(
        color: colors.surfacePage,
        borderRadius: BorderRadius.circular(GtRadius.sm),
        border: Border.all(color: colors.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          bar(colors.textPrimary, 28, 6),
          bar(colors.accent, 18, 10),
          bar(colors.action, 38, 14),
        ],
      ),
    );
  }
}
