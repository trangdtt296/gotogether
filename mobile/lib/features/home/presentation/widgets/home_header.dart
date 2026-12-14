import 'package:gotogether/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Hàng đầu APP-07: nút chọn thành phố (STT 1) và chuông thông báo (STT 2), rồi lời chào (STT 3).
class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.cityName,
    required this.displayName,
    required this.hasUnread,
    required this.onCityTap,
    required this.onBellTap,
  });

  final String cityName;
  final String displayName;
  final bool hasUnread;
  final VoidCallback? onCityTap;
  final VoidCallback? onBellTap;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          // Chuông luôn sát mép phải, thẳng với các thẻ bên dưới
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: _CityButton(name: cityName, onTap: onCityTap),
            ),
            _BellButton(hasUnread: hasUnread, onTap: onBellTap),
          ],
        ),
        const SizedBox(height: GtSpace.s3),
        // STT 3: tên dài thì cắt và thêm "…"
        Text(
          'Chào $displayName!',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GtTextStyles.displayLg.copyWith(color: c.textPrimary),
        ),
      ],
    );
  }
}

class _CityButton extends StatelessWidget {
  const _CityButton({required this.name, required this.onTap});

  final String name;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return Semantics(
      button: true,
      label: 'Thành phố đang xem: $name. Bấm để đổi thành phố',
      excludeSemantics: true,
      child: Material(
        color: c.surfaceCard,
        shape: StadiumBorder(side: BorderSide(color: c.borderHairline, width: 1.5)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: GtSize.touchMin),
            padding: const EdgeInsets.fromLTRB(GtSpace.s3, 0, GtSpace.s3, 0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                GtIcon(GtIconName.pin, size: GtSize.iconSm, color: c.brandCoral),
                const SizedBox(width: GtSpace.s1),
                Flexible(
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GtTextStyles.labelMd.copyWith(color: c.textPrimary),
                  ),
                ),
                const SizedBox(width: GtSpace.s1),
                RotatedBox(
                  quarterTurns: 1,
                  child: GtIcon(GtIconName.chevronRight, size: GtSize.iconSm, color: c.textPrimary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// BR-09: chấm đỏ khi có thông báo chưa đọc.
class _BellButton extends StatelessWidget {
  const _BellButton({required this.hasUnread, required this.onTap});

  final bool hasUnread;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return Semantics(
      button: true,
      label: hasUnread ? 'Thông báo, có thông báo chưa đọc' : 'Thông báo',
      excludeSemantics: true,
      child: Material(
        color: c.surfaceCard,
        shape: CircleBorder(side: BorderSide(color: c.borderHairline, width: 1.5)),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox.square(
            dimension: GtSize.touchMin,
            child: Stack(
              alignment: Alignment.center,
              children: [
                GtIcon(GtIconName.bell, color: c.textPrimary),
                if (hasUnread)
                  Positioned(
                    top: 10,
                    right: 11,
                    child: Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: c.action,
                        shape: BoxShape.circle,
                        border: Border.all(color: c.surfaceCard, width: 2),
                      ),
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
