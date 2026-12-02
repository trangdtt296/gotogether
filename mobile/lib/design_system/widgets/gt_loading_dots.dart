import 'package:gotogether/design_system/theme/gt_theme.dart';
import 'package:material_ui/material_ui.dart';

/// 3 chấm màn chờ (APP-01 BR-03, design system · Motion): nhịp 1200ms, mỗi chấm lệch 150ms.
/// Mặc định màu action. Giảm chuyển động: đứng yên, độ đậm tăng dần.
class GtLoadingDots extends StatefulWidget {
  const GtLoadingDots({super.key, this.color});

  final Color? color;

  @override
  State<GtLoadingDots> createState() => _GtLoadingDotsState();
}

class _GtLoadingDotsState extends State<GtLoadingDots> with SingleTickerProviderStateMixin {
  static const _period = 1200;
  static const _stagger = 150;

  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: _period),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = context.gtReduceMotion;
    final color = widget.color ?? context.gt.action;
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) => Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(3, (i) {
          // Pha của chấm i: lệch 150ms; 0→1→0 trong nửa đầu chu kỳ (ease-in-out)
          final phase = (_c.value - i * _stagger / _period) % 1.0;
          final wave = phase < 0.5 ? Curves.easeInOut.transform(1 - (4 * phase - 1).abs()) : 0.0;
          final scale = reduceMotion ? 1.0 : 0.6 + 0.4 * wave;
          final opacity = reduceMotion ? 0.4 + 0.25 * i : 0.3 + 0.7 * wave;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: Opacity(
              opacity: opacity.clamp(0.25, 1.0),
              child: Transform.scale(
                scale: scale,
                child: Container(
                  width: 11,
                  height: 11,
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
