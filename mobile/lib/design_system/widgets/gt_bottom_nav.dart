import 'package:gotogether/design_system/theme/gt_theme.dart';
import 'package:gotogether/design_system/tokens/gt_tokens.g.dart';
import 'package:gotogether/design_system/widgets/gt_badge.dart';
import 'package:gotogether/design_system/widgets/gt_icon.dart';
import 'package:material_ui/material_ui.dart';

class GtBottomNavItem {
  const GtBottomNavItem({required this.icon, required this.label, this.badgeCount = 0});

  final GtIconName icon;
  final String label;
  final int badgeCount;
}

/// Thanh điều hướng dưới (design system · BottomNav): cao 64 + safe area, nền surface-card, viền
/// trên border-hairline, luôn hiện nhãn. Tab đang chọn có 3 tín hiệu (không chỉ màu): gạch 3px
/// action phía trên + nền tròn action-tint sau icon + màu action / chữ action-text đậm.
/// Ẩn ở màn toàn màn hình (camera APP-18, APP-19, poster APP-25, APP-43, luồng đăng nhập).
class GtBottomNav extends StatelessWidget {
  const GtBottomNav({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  final List<GtBottomNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surfaceCard,
        border: Border(top: BorderSide(color: c.borderHairline)),
      ),
      // Thanh cao cố định, 5 tab chia đều: giới hạn cỡ chữ hệ thống để nhãn không bị cắt
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.2,
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: GtSize.bottomnav,
            child: Row(
              children: [
                for (var i = 0; i < items.length; i++)
                  Expanded(
                    child: _NavTab(
                      item: items[i],
                      selected: i == currentIndex,
                      position: '${i + 1}/${items.length}',
                      onTap: () => onTap(i),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavTab extends StatelessWidget {
  const _NavTab({
    required this.item,
    required this.selected,
    required this.position,
    required this.onTap,
  });

  final GtBottomNavItem item;
  final bool selected;
  final String position;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final iconColor = selected ? c.action : c.textSecondary;
    final badge = item.badgeCount > 0 ? ', ${item.badgeCount} mục mới' : '';
    return Semantics(
      button: true,
      selected: selected,
      label: '${item.label}$badge, tab $position',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            AnimatedContainer(
              duration: GtDurations.base,
              width: 32,
              height: 3,
              decoration: BoxDecoration(
                color: selected ? c.action : Colors.transparent,
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(3)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: GtSpace.s2),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      AnimatedContainer(
                        duration: GtDurations.base,
                        width: 40,
                        height: 30,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: selected ? c.actionTint : Colors.transparent,
                          borderRadius: BorderRadius.circular(GtRadius.pill),
                        ),
                        child: GtIcon(item.icon, color: iconColor),
                      ),
                      if (item.badgeCount > 0)
                        Positioned(right: -2, top: -4, child: GtCountBadge(count: item.badgeCount)),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GtTextStyles.overline.copyWith(
                      letterSpacing: 0,
                      color: selected ? c.actionText : c.textSecondary,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
