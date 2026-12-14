import 'package:gotogether/design_system/theme/gt_theme.dart';
import 'package:gotogether/design_system/tokens/gt_tokens.g.dart';
import 'package:gotogether/design_system/widgets/gt_icon.dart';
import 'package:material_ui/material_ui.dart';

/// Thẻ (design system · Card): nền surface-card, bo radius-md, viền 1px border-hairline,
/// padding space-4, không bóng trên giấy kem. [floating] = thẻ nổi trên ảnh / bản đồ (shadow-card).
/// Không lồng thẻ trong thẻ.
class GtCard extends StatelessWidget {
  const GtCard({
    super.key,
    required this.child,
    this.title,
    this.padding = const EdgeInsets.all(GtSpace.s4),
    this.floating = false,
    this.onTap,
  });

  final Widget child;
  final String? title;
  final EdgeInsetsGeometry padding;
  final bool floating;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final radius = BorderRadius.circular(GtRadius.md);
    final body = Padding(
      padding: padding,
      child: title == null
          ? child
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title!, style: GtTextStyles.displaySm.copyWith(color: c.textPrimary)),
                const SizedBox(height: GtSpace.s2),
                DefaultTextStyle.merge(
                  style: GtTextStyles.bodySm.copyWith(color: c.textSecondary),
                  child: child,
                ),
              ],
            ),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: c.borderHairline),
        boxShadow: floating ? context.gtShadows.card : context.gtShadows.none,
      ),
      child: Material(
        color: c.surfaceCard,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: onTap == null ? body : InkWell(onTap: onTap, child: body),
      ),
    );
  }
}

/// Hàng danh sách: cao tối thiểu 64, [leading] (avatar 40) bên trái, tiêu đề body-md, phụ đề
/// body-sm text-secondary, chevron 20 bên phải khi bấm được. Phân cách dùng [GtListDivider].
class GtListTile extends StatelessWidget {
  const GtListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;

  /// Mặc định là chevron khi có [onTap].
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final end =
        trailing ??
        (onTap == null
            ? null
            : GtIcon(GtIconName.chevronRight, size: GtSize.iconSm, color: c.textSecondary));
    return InkWell(
      onTap: onTap,
      // App cảm ứng: không giữ focus sau khi chạm, tránh dòng bị tô xám mãi (focus highlight)
      canRequestFocus: false,
      hoverColor: Colors.transparent,
      highlightColor: c.surfaceSunken,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: GtSpace.s4, vertical: GtSpace.s3),
          child: Row(
            children: [
              if (leading != null) ...[
                // Center để icon giữ đúng cỡ của nó, không bị kéo giãn cho đầy khung 40
                SizedBox.square(
                  dimension: GtSize.avatar,
                  child: Center(child: leading),
                ),
                const SizedBox(width: GtSpace.s4),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title, style: GtTextStyles.bodyMd.copyWith(color: c.textPrimary)),
                    if (subtitle != null)
                      Text(subtitle!, style: GtTextStyles.bodySm.copyWith(color: c.textSecondary)),
                  ],
                ),
              ),
              if (end != null) ...[const SizedBox(width: GtSpace.s2), end],
            ],
          ),
        ),
      ),
    );
  }
}

/// Đường phân cách giữa các GtListTile: 1px border-hairline, thụt lề 56 để thẳng với chữ.
class GtListDivider extends StatelessWidget {
  const GtListDivider({super.key, this.indent = 56});

  final double indent;

  @override
  Widget build(BuildContext context) =>
      Divider(height: 1, thickness: 1, indent: indent, color: context.gt.borderHairline);
}
