/// Con tem của nhiệm vụ (APP-20 BR-01): viền tròn đứt nét, tên thành phố và ngày hoàn thành.
library;

import 'dart:math' as math;

import 'package:gotogether/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

class StampBadge extends StatelessWidget {
  const StampBadge({super.key, required this.city, required this.dateLabel, this.size = 160});

  final String city;
  final String dateLabel;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final k = size / 160;
    return Transform.rotate(
      angle: -10 * math.pi / 180,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: c.surfaceCard,
          border: Border.all(color: c.action, width: 5 * k),
        ),
        padding: EdgeInsets.all(8 * k),
        child: CustomPaint(
          painter: _DashedRingPainter(c.action, k),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GtIcon(GtIconName.pin, size: 40 * k, color: c.action),
              SizedBox(height: 6 * k),
              Text(
                city.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GtTextStyles.labelMd.copyWith(fontSize: 13 * k, color: c.action),
              ),
              Text(
                dateLabel,
                style: GtTextStyles.labelMd.copyWith(fontSize: 11 * k, color: c.action),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashedRingPainter extends CustomPainter {
  _DashedRingPainter(this.color, this.k);

  final Color color;
  final double k;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2 * k;
    final radius = size.width / 2 - 2 * k;
    final center = size.center(Offset.zero);
    const dashes = 36;
    for (var i = 0; i < dashes; i++) {
      final start = 2 * math.pi * i / dashes;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        math.pi / dashes,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashedRingPainter old) => old.color != color || old.k != k;
}
