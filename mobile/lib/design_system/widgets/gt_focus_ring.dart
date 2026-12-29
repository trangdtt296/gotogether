import 'package:gotogether/design_system/theme/gt_theme.dart';
import 'package:gotogether/design_system/tokens/gt_tokens.g.dart';
import 'package:material_ui/material_ui.dart';

/// Vòng focus chung: border-focus dày 2px, cách control 2px (không chiếm chỗ trong layout).
/// Chỉ hiện khi điều khiển bằng bàn phím / switch access (design system · Accessibility).
class GtFocusRing extends StatelessWidget {
  const GtFocusRing({
    super.key,
    required this.focused,
    required this.child,
    this.borderRadius = BorderRadius.zero,
    this.shape = BoxShape.rectangle,
  });

  final bool focused;
  final Widget child;
  final BorderRadius borderRadius;
  final BoxShape shape;

  @override
  Widget build(BuildContext context) {
    const gap = GtSize.focusRing * 2;
    return Stack(
      // Giữ nguyên bề ngang cha giao, để nút trong cột stretch không co lại rồi dạt trái
      fit: StackFit.passthrough,
      clipBehavior: Clip.none,
      children: [
        child,
        if (focused)
          Positioned(
            left: -gap,
            top: -gap,
            right: -gap,
            bottom: -gap,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: shape,
                  borderRadius: shape == BoxShape.circle
                      ? null
                      : borderRadius.add(BorderRadius.circular(gap)),
                  border: Border.all(color: context.gt.borderFocus, width: GtSize.focusRing),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
