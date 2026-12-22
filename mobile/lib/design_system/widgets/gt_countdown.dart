import 'dart:math' as math;

import 'package:gotogether/design_system/theme/gt_theme.dart';
import 'package:gotogether/design_system/tokens/gt_tokens.g.dart';
import 'package:material_ui/material_ui.dart';

/// Đồng hồ đếm ngược dạng vòng (design system · Countdown, APP-18/19). Widget chỉ VẼ; thời gian
/// còn lại do controller tính từ giờ máy chủ và truyền vào mỗi giây.
/// Ngưỡng: > 30s chữ text-primary · ≤ 30s warning-text · ≤ 10s danger-text + nhịp đập 1s.
/// Luôn kèm vòng tiến trình và [caption] (câu trạng thái từ MSG) – màu không là tín hiệu duy nhất.
/// Trình đọc màn hình chỉ báo ở mốc 60s / 30s / 10s, không đọc từng giây.
class GtCountdownRing extends StatefulWidget {
  const GtCountdownRing({super.key, required this.remaining, required this.total, this.caption});

  final Duration remaining;
  final Duration total;
  final String? caption;

  @override
  State<GtCountdownRing> createState() => _GtCountdownRingState();
}

class _GtCountdownRingState extends State<GtCountdownRing> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
  );

  int get _seconds => widget.remaining.inSeconds.clamp(0, 1 << 31);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncPulse();
  }

  @override
  void didUpdateWidget(GtCountdownRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncPulse();
  }

  void _syncPulse() {
    final shouldPulse = _seconds <= 10 && _seconds > 0 && !context.gtReduceMotion;
    if (shouldPulse && !_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    } else if (!shouldPulse && _pulse.isAnimating) {
      _pulse
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final s = _seconds;
    final (Color ring, Color text) = s <= 10
        ? (c.danger, c.dangerText)
        : (s <= 30 ? (c.warning, c.warningText) : (c.success, c.textPrimary));
    final totalMs = math.max(widget.total.inMilliseconds, 1);
    final progress = (widget.remaining.inMilliseconds / totalMs).clamp(0.0, 1.0);
    final label = '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';
    final milestone = s == 60 || s == 30 || s == 10;

    return Semantics(
      liveRegion: milestone,
      label: milestone ? 'Còn $s giây' : null,
      excludeSemantics: !milestone,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ScaleTransition(
            scale: Tween<double>(begin: 1, end: 1.04).animate(_pulse),
            child: SizedBox.square(
              dimension: 104,
              child: CustomPaint(
                painter: _RingPainter(progress: progress, track: c.surfaceSunken, color: ring),
                child: Center(
                  child: Text(
                    label,
                    // numeral-xl thu về 28px để "mm:ss" vừa trong vòng 104px
                    style: GtTextStyles.numeralXl.copyWith(
                      fontSize: 28,
                      color: text,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (widget.caption != null) ...[
            const SizedBox(height: GtSpace.s2),
            Text(
              widget.caption!,
              textAlign: TextAlign.center,
              style: GtTextStyles.bodySm.copyWith(color: text, fontWeight: FontWeight.w700),
            ),
          ],
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({required this.progress, required this.track, required this.color});

  final double progress;
  final Color track;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 9.0;
    final rect = (Offset.zero & size).deflate(stroke / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawArc(rect, 0, math.pi * 2, false, paint..color = track)
      ..drawArc(rect, -math.pi / 2, math.pi * 2 * progress, false, paint..color = color);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.color != color || old.track != track;
}
