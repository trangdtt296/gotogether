import 'dart:math' as math;

import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/passport/domain/passport_models.dart';
import 'package:gotogether/features/passport/presentation/widgets/stamp_picture.dart';
import 'package:material_ui/material_ui.dart';

/// Con dấu mực trong hộ chiếu (APP-22 STT 5). Mỗi độ khó một hình để nhận ra không cần dựa vào màu:
/// Dễ là dấu tròn, Vừa là dấu chữ nhật, Khó là dấu 8 cạnh.
///
/// Đã có tem: hai viền liền, tên thành phố ở trên, biểu tượng ở giữa, [caption] ở dưới.
/// Chưa có tem: viền nét đứt cùng hình, [child] ở giữa.
class StampMark extends StatelessWidget {
  const StampMark({
    super.key,
    required this.difficulty,
    required this.size,
    required this.kind,
    this.city = '',
    this.caption,
    this.child,
    this.background,
    this.icon,
  });

  final PassportDifficulty difficulty;
  final double size;
  final PassportCell kind;

  final String city;

  /// Ngày hoàn thành; không có thì ghi tên độ khó.
  final String? caption;

  /// Nội dung ô chưa có tem. Mặc định: biểu tượng của độ khó.
  final Widget? child;

  /// Nền giấy đặc dưới con dấu, dùng khi tem nằm trên ảnh.
  final Color? background;

  /// Hình của nhiệm vụ; null thì dùng hình theo độ khó.
  final StampIcon? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final (name, ink, tilt) = switch (difficulty) {
      PassportDifficulty.easy => ('Dễ', c.diffEasyText, -9.0),
      PassportDifficulty.medium => ('Vừa', c.diffMediumText, 5.0),
      PassportDifficulty.hard => ('Khó', c.diffHardText, -4.0),
    };
    final stamped = kind == PassportCell.stamped;
    final line = switch (kind) {
      PassportCell.stamped => ink,
      PassportCell.missed => c.borderStrong,
      PassportCell.upcoming => ink.withValues(alpha: 0.35),
      _ => ink.withValues(alpha: 0.6),
    };
    return Transform.rotate(
      // Ô trống nằm thẳng, chỉ con dấu đã đóng mới nghiêng
      angle: stamped ? tilt * math.pi / 180 : 0,
      child: CustomPaint(
        painter: _StampPainter(
          difficulty: difficulty,
          line: line,
          fill: background,
          stamped: stamped,
        ),
        child: SizedBox.square(
          dimension: size,
          child: stamped
              ? _Ink(
                  difficulty: difficulty,
                  icon: icon,
                  size: size,
                  city: city,
                  caption: caption ?? name,
                  color: ink,
                )
              : Center(
                  child:
                      child ?? StampMotif(difficulty: difficulty, size: size * 0.34, color: line),
                ),
        ),
      ),
    );
  }
}

/// Chữ và biểu tượng của con dấu, tính theo khung 120.
class _Ink extends StatelessWidget {
  const _Ink({
    required this.difficulty,
    required this.size,
    required this.city,
    required this.caption,
    required this.color,
    required this.icon,
  });

  final PassportDifficulty difficulty;
  final StampIcon? icon;
  final double size;
  final String city;
  final String caption;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final k = size / 120;
    // Vừa lòng dấu tròn (hẹp nhất); dùng chung để cỡ chữ 3 loại tem bằng nhau
    const width = 62.0;
    // Tên dài thu nhỏ cho vừa lòng con dấu, không cắt "…"
    Widget line(String text, double fontSize) => SizedBox(
      width: width * k,
      height: fontSize * 1.3 * k,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          text,
          maxLines: 1,
          softWrap: false,
          style: GtTextStyles.labelMd.copyWith(
            fontSize: fontSize * k,
            height: 1.3,
            letterSpacing: 0.6 * k,
            color: color,
          ),
        ),
      ),
    );
    // Chữ là một phần của hình: không phóng theo cỡ chữ hệ thống để không đè lên viền
    return MediaQuery.withNoTextScaling(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          line(city.toUpperCase(), 14),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 2 * k),
            child: StampPicture(icon: icon, difficulty: difficulty, size: 34 * k, color: color),
          ),
          line(caption, 12),
        ],
      ),
    );
  }
}

/// Biểu tượng đặc của độ khó, như hình khắc trên con dấu: Dễ ghim, Vừa máy ảnh, Khó ngôi sao.
class StampMotif extends StatelessWidget {
  const StampMotif({super.key, required this.difficulty, required this.size, required this.color});

  final PassportDifficulty difficulty;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _MotifPainter(difficulty, color));
}

class _MotifPainter extends CustomPainter {
  const _MotifPainter(this.difficulty, this.color);

  final PassportDifficulty difficulty;
  final Color color;

  // Vẽ theo khung 24; evenOdd để khoét lỗ, thấy nền giấy bên dưới
  @override
  void paint(Canvas canvas, Size size) {
    const center = Offset(12, 12.5);
    final path = switch (difficulty) {
      PassportDifficulty.easy =>
        Path()
          ..moveTo(12, 23)
          ..cubicTo(8, 17.5, 4, 14, 4, 9)
          ..arcToPoint(const Offset(20, 9), radius: const Radius.circular(8))
          ..cubicTo(20, 14, 16, 17.5, 12, 23)
          ..close()
          ..addOval(Rect.fromCircle(center: const Offset(12, 9), radius: 3.2)),
      PassportDifficulty.medium =>
        Path()
          ..addPolygon(const [
            Offset(1, 7),
            Offset(6.5, 7),
            Offset(8.5, 3.5),
            Offset(15.5, 3.5),
            Offset(17.5, 7),
            Offset(23, 7),
            Offset(23, 21),
            Offset(1, 21),
          ], true)
          ..addOval(Rect.fromCircle(center: const Offset(12, 13.5), radius: 4.8))
          ..addOval(Rect.fromCircle(center: const Offset(12, 13.5), radius: 2.4)),
      PassportDifficulty.hard =>
        Path()..addPolygon([
          for (var i = 0; i < 10; i++)
            center + Offset.fromDirection(-math.pi / 2 + i * math.pi / 5, i.isEven ? 12 : 5.2),
        ], true),
    }..fillType = PathFillType.evenOdd;
    canvas
      ..scale(size.width / 24)
      ..drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_MotifPainter old) => old.difficulty != difficulty || old.color != color;
}

class _StampPainter extends CustomPainter {
  const _StampPainter({
    required this.difficulty,
    required this.line,
    required this.fill,
    required this.stamped,
  });

  final PassportDifficulty difficulty;
  final Color line;
  final Color? fill;
  final bool stamped;

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 120;
    final outer = _shape(size, 4 * k);
    if (fill case final fill?) canvas.drawPath(_shape(size, 0), Paint()..color = fill);
    final stroke = Paint()
      ..color = line
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.miter;
    if (stamped) {
      canvas
        ..drawPath(outer, stroke..strokeWidth = 4 * k)
        ..drawPath(_shape(size, 10 * k), stroke..strokeWidth = math.max(1, 1.5 * k));
    } else {
      _dash(canvas, outer, stroke..strokeWidth = math.max(1.5, 2 * k), 6 * k);
    }
  }

  Path _shape(Size size, double inset) {
    final rect = (Offset.zero & size).deflate(inset);
    return switch (difficulty) {
      PassportDifficulty.easy => Path()..addOval(rect),
      PassportDifficulty.medium =>
        Path()..addRect(
          Rect.fromCenter(
            center: rect.center,
            width: rect.width,
            height: rect.height - size.height * 0.14,
          ),
        ),
      PassportDifficulty.hard =>
        Path()..addPolygon([
          for (var i = 0; i < 8; i++)
            rect.center +
                Offset.fromDirection(math.pi / 8 + i * math.pi / 4, rect.width / 2 * 1.06),
        ], true),
    };
  }

  void _dash(Canvas canvas, Path path, Paint paint, double dash) {
    for (final metric in path.computeMetrics()) {
      for (var start = 0.0; start < metric.length; start += dash * 1.8) {
        canvas.drawPath(metric.extractPath(start, start + dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_StampPainter old) =>
      old.difficulty != difficulty ||
      old.line != line ||
      old.fill != fill ||
      old.stamped != stamped;
}
