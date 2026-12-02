import 'dart:math' as math;

import 'package:gotogether/design_system/tokens/gt_tokens.g.dart';
import 'package:material_ui/material_ui.dart';

/// Màu thương hiệu cố định (APP-01 BR-09: màn chờ không đổi theo dark mode).
const GtColors _brand = GtColors.light;

/// Biểu tượng tem thư GoTogether nghiêng -6° kèm họa tiết trang trí xung quanh (APP-01 §5.1).
class SplashLogo extends StatelessWidget {
  const SplashLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 320,
      height: 224,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // APP-01 STT 2: họa tiết chỉ trang trí, trình đọc màn hình bỏ qua
          ExcludeSemantics(
            child: CustomPaint(size: const Size(320, 224), painter: _SplashDecorationsPainter()),
          ),
          Transform.rotate(
            angle: -6 * math.pi / 180,
            child: CustomPaint(size: const Size(144, 144), painter: _SplashStampPainter()),
          ),
        ],
      ),
    );
  }
}

class _SplashDecorationsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 375;
    final sy = size.height / 260;
    Offset p(double x, double y) => Offset(x * sx, y * sy);

    canvas
      ..drawCircle(p(70, 40), 11 * sx, Paint()..color = _brand.brandMint)
      ..drawPath(_starPath(p(316, 48), 16 * sx), Paint()..color = _brand.brandMustard)
      ..drawCircle(
        p(318, 200),
        10 * sx,
        Paint()
          ..color = _brand.brandCoral
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4.5 * sx,
      )
      ..drawCircle(p(96, 118), 4 * sx, Paint()..color = _brand.brandCoral)
      ..drawCircle(p(290, 128), 4.5 * sx, Paint()..color = _brand.brandSky)
      ..drawCircle(p(272, 236), 3.5 * sx, Paint()..color = _brand.brandInk.withValues(alpha: 0.5));

    final wave = Path()
      ..moveTo(40 * sx, 196 * sy)
      ..quadraticBezierTo(50 * sx, 184 * sy, 60 * sx, 196 * sy)
      ..quadraticBezierTo(70 * sx, 208 * sy, 80 * sx, 196 * sy);
    canvas.drawPath(
      wave,
      Paint()
        ..color = _brand.brandSky
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.5 * sx
        ..strokeCap = StrokeCap.round,
    );
  }

  static Path _starPath(Offset center, double outerRadius) {
    const points = 5;
    final innerRadius = outerRadius * 0.44;
    final path = Path();
    for (var i = 0; i < points * 2; i++) {
      final r = i.isEven ? outerRadius : innerRadius;
      final angle = -math.pi / 2 + i * math.pi / points;
      final x = center.dx + math.cos(angle) * r;
      final y = center.dy + math.sin(angle) * r;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    return path..close();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SplashStampPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    final stampRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(6 * s, 6 * s, 88 * s, 88 * s),
      Radius.circular(2 * s),
    );

    // Đục lỗ viền tem bằng Path.difference
    var stampPath = Path()..addRRect(stampRect);
    final holePaint = Path();
    for (var pos = 6.0; pos <= 94.0; pos += 8.0) {
      holePaint
        ..addOval(Rect.fromCircle(center: Offset(pos * s, 6 * s), radius: 3.4 * s))
        ..addOval(Rect.fromCircle(center: Offset(pos * s, 94 * s), radius: 3.4 * s))
        ..addOval(Rect.fromCircle(center: Offset(6 * s, pos * s), radius: 3.4 * s))
        ..addOval(Rect.fromCircle(center: Offset(94 * s, pos * s), radius: 3.4 * s));
    }
    stampPath = Path.combine(PathOperation.difference, stampPath, holePaint);
    canvas.drawPath(stampPath, Paint()..color = _brand.brandCoral);

    _drawDashedFrame(canvas, s);
    _drawRoutes(canvas, s);
    _drawPin(canvas, s);
  }

  static void _drawDashedFrame(Canvas canvas, double s) {
    final frame = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(14.5 * s, 14.5 * s, 71 * s, 71 * s),
          Radius.circular(2 * s),
        ),
      );
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3 * s;
    for (final metric in frame.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 4.6 * s) {
        final end = math.min(d + 2.2 * s, metric.length);
        canvas.drawPath(metric.extractPath(d, end), paint);
      }
    }
  }

  static void _drawRoutes(Canvas canvas, double s) {
    _drawDottedArc(
      canvas,
      s,
      Offset(26 * s, 79 * s),
      Offset(28 * s, 61 * s),
      Offset(50 * s, 59 * s),
      Colors.white,
    );
    _drawDottedArc(
      canvas,
      s,
      Offset(74 * s, 79 * s),
      Offset(72 * s, 61 * s),
      Offset(50 * s, 59 * s),
      _brand.brandMustard,
    );
    canvas
      ..drawCircle(Offset(26 * s, 79 * s), 6.5 * s, Paint()..color = Colors.white)
      ..drawCircle(Offset(74 * s, 79 * s), 6.5 * s, Paint()..color = _brand.brandMustard);
  }

  static void _drawDottedArc(
    Canvas canvas,
    double s,
    Offset start,
    Offset ctrl,
    Offset end,
    Color color,
  ) {
    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..quadraticBezierTo(ctrl.dx, ctrl.dy, end.dx, end.dy);
    final paint = Paint()..color = color;
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d <= metric.length; d += 9.5 * s) {
        final pos = metric.getTangentForOffset(d)?.position;
        if (pos != null) canvas.drawCircle(pos, 3 * s, paint);
      }
    }
  }

  static void _drawPin(Canvas canvas, double s) {
    canvas
      ..save()
      ..translate(50 * s, 32 * s)
      ..scale(0.8 * s);
    final pin = Path()
      ..moveTo(0, 30)
      ..cubicTo(-5, 21, -15, 13, -15, 0)
      ..arcToPoint(const Offset(15, 0), radius: const Radius.circular(15))
      ..cubicTo(15, 13, 5, 21, 0, 30)
      ..close();
    canvas
      ..drawPath(pin, Paint()..color = Colors.white)
      ..drawCircle(Offset.zero, 6.5, Paint()..color = _brand.brandCoral)
      ..restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
