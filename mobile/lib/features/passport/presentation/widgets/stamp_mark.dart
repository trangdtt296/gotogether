import 'dart:math' as math;

import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/passport/domain/passport_models.dart';
import 'package:material_ui/material_ui.dart';

/// Dấu tem trong hộ chiếu. Mỗi độ khó một hình để nhận ra không cần dựa vào màu:
/// Dễ là dấu tròn, Vừa là tem răng cưa, Khó là huy hiệu 8 cạnh.
class StampMark extends StatelessWidget {
  const StampMark({
    super.key,
    required this.difficulty,
    required this.size,
    required this.kind,
    this.child,
    this.background,
    this.strokeWidth = 2.5,
  });

  final PassportDifficulty difficulty;
  final double size;
  final PassportCell kind;

  /// Mặc định: biểu tượng và tên độ khó.
  final Widget? child;

  /// Nền đặc dưới màu tem, dùng khi tem nằm trên ảnh.
  final Color? background;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final (name, icon, color, text, tilt) = switch (difficulty) {
      PassportDifficulty.easy => ('Dễ', GtIconName.pin, c.diffEasy, c.diffEasyText, -9.0),
      PassportDifficulty.medium => ('Vừa', GtIconName.camera, c.diffMedium, c.diffMediumText, 5.0),
      PassportDifficulty.hard => ('Khó', GtIconName.star, c.diffHard, c.diffHardText, -4.0),
    };
    final stamped = kind == PassportCell.stamped;
    final missed = kind == PassportCell.missed;
    final fill = missed ? c.surfaceSunken : color.withValues(alpha: stamped ? 0.16 : 0.05);
    return Transform.rotate(
      angle: tilt * math.pi / 180,
      child: CustomPaint(
        painter: _StampPainter(
          difficulty: difficulty,
          line: missed ? c.borderStrong.withValues(alpha: 0.5) : color,
          fill: background == null ? fill : Color.alphaBlend(fill, background!),
          dashed: !stamped && !missed,
          strokeWidth: strokeWidth,
        ),
        child: SizedBox.square(
          dimension: size,
          child: Center(
            child:
                child ??
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GtIcon(icon, size: size * 0.3, color: text),
                    Text(
                      name,
                      style: GtTextStyles.overline.copyWith(color: text, letterSpacing: 0),
                    ),
                  ],
                ),
          ),
        ),
      ),
    );
  }
}

class _StampPainter extends CustomPainter {
  const _StampPainter({
    required this.difficulty,
    required this.line,
    required this.fill,
    required this.dashed,
    required this.strokeWidth,
  });

  final PassportDifficulty difficulty;
  final Color line;
  final Color fill;

  /// Ô chưa có tem: viền nét đứt.
  final bool dashed;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final outer = _shape(size, 1.5);
    canvas.drawPath(outer, Paint()..color = fill);
    final stroke = Paint()
      ..color = line
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (dashed) {
      _dash(canvas, outer, stroke);
    } else {
      canvas.drawPath(outer, stroke);
      // Viền trong mảnh cho giống con dấu
      _dash(canvas, _shape(size, size.width * 0.11), stroke..strokeWidth = 1.2);
    }
  }

  Path _shape(Size size, double inset) {
    final rect = (Offset.zero & size).deflate(inset);
    return switch (difficulty) {
      PassportDifficulty.easy => Path()..addOval(rect),
      PassportDifficulty.medium => _perforated(rect),
      PassportDifficulty.hard =>
        Path()..addPolygon([
          for (var i = 0; i < 8; i++)
            rect.center +
                Offset.fromDirection(math.pi / 8 + i * math.pi / 4, rect.width / 2 * 1.04),
        ], true),
    };
  }

  /// Tem bưu chính: hình vuông có răng cưa khoét vào 4 cạnh.
  Path _perforated(Rect rect) {
    const teeth = 5;
    final r = rect.deflate(rect.width * 0.04);
    final corners = [r.topLeft, r.topRight, r.bottomRight, r.bottomLeft];
    final path = Path()..moveTo(r.left, r.top);
    for (var side = 0; side < 4; side++) {
      final from = corners[side];
      final step = (corners[(side + 1) % 4] - from) / (teeth * 2 + 1);
      for (var i = 0; i < teeth; i++) {
        final start = from + step * (i * 2 + 1.0);
        final end = start + step;
        path
          ..lineTo(start.dx, start.dy)
          ..arcToPoint(end, radius: Radius.circular(step.distance / 2), clockwise: false);
      }
      path.lineTo(corners[(side + 1) % 4].dx, corners[(side + 1) % 4].dy);
    }
    return path..close();
  }

  void _dash(Canvas canvas, Path path, Paint paint) {
    for (final metric in path.computeMetrics()) {
      for (var start = 0.0; start < metric.length; start += 9) {
        canvas.drawPath(metric.extractPath(start, start + 5), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_StampPainter old) =>
      old.difficulty != difficulty ||
      old.line != line ||
      old.fill != fill ||
      old.dashed != dashed ||
      old.strokeWidth != strokeWidth;
}
