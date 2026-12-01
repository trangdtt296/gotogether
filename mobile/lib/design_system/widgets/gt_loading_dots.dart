import 'package:gotogether/design_system/tokens/gt_colors.dart';
import 'package:material_ui/material_ui.dart';

/// 3 chấm nhảy khi đang tải (spin-w / spin-d của wireframe).
class GtLoadingDots extends StatefulWidget {
  const GtLoadingDots({super.key, this.color = GtColors.red});

  final Color color;

  @override
  State<GtLoadingDots> createState() => _GtLoadingDotsState();
}

class _GtLoadingDotsState extends State<GtLoadingDots> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) => Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(3, (i) {
          final t = ((_c.value * 3) - i).clamp(0.0, 1.0);
          final scale = 0.6 + 0.4 * (1 - (2 * t - 1).abs());
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Transform.scale(
              scale: scale,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(color: widget.color, shape: BoxShape.circle),
              ),
            ),
          );
        }),
      ),
    );
  }
}
