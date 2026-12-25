import 'dart:async';

import 'package:gotogether/core/time/vn_time.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/auth/presentation/controllers/app04_otp_controller.dart';
import 'package:material_ui/material_ui.dart';

/// STT 7, 8, 10: đang kiểm tra / dòng lỗi (đã hiện trong ô mã) / đếm ngược / nút "Gửi lại mã".
/// Tự vẽ lại từng giây cho dòng đếm ngược (mục 8 STT 8), phần còn lại của màn hình không vẽ lại.
class OtpStatusLine extends StatefulWidget {
  const OtpStatusLine({super.key, required this.state, required this.onResend});

  final App04OtpState state;
  final VoidCallback? onResend;

  @override
  State<OtpStatusLine> createState() => _OtpStatusLineState();
}

class _OtpStatusLineState extends State<OtpStatusLine> {
  late final Timer _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final state = widget.state;
    if (state.isVerifying) {
      // STT 10
      return Semantics(
        liveRegion: true,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GtLoadingDots(color: c.actionText),
            const SizedBox(width: GtSpace.s2),
            Text('Đang kiểm tra mã…', style: GtTextStyles.bodyMd.copyWith(color: c.textSecondary)),
          ],
        ),
      );
    }
    final remaining = state.resendAt.difference(DateTime.now());
    final canResend = state.resendUnlocked || remaining <= Duration.zero;
    if (state.isResending || canResend) {
      // A1 bước 1, E2, E3: nút chữ "Gửi lại mã"
      return Center(
        child: state.isResending
            ? SizedBox(
                height: GtSize.touchMin,
                child: Center(child: GtLoadingDots(color: c.actionText)),
              )
            : GtTextLink(label: 'Gửi lại mã', onTap: widget.onResend),
      );
    }
    // STT 7: dòng báo lỗi thay chỗ dòng đếm ngược
    if (state.error != null) return const SizedBox.shrink();
    final seconds = (remaining.inMilliseconds / 1000).ceil();
    final text = 'Gửi lại mã sau ${seconds ~/ 60}:${twoDigits(seconds % 60)}';
    return SizedBox(
      height: GtSize.touchMin,
      child: Center(
        child: Text(text, style: GtTextStyles.bodyMd.copyWith(color: c.textSecondary)),
      ),
    );
  }
}

/// STT 9: gợi ý khi không nhận được mã; thời hạn mã theo ADM-22.
class OtpSpamHint extends StatelessWidget {
  const OtpSpamHint({super.key, required this.ttlMinutes});

  final int ttlMinutes;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return Container(
      padding: const EdgeInsets.all(GtSpace.s4),
      decoration: BoxDecoration(
        color: c.surfaceSunken,
        borderRadius: BorderRadius.circular(GtRadius.md),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GtIcon(GtIconName.mail, color: c.textSecondary),
          const SizedBox(width: GtSpace.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Không nhận được mã?',
                  style: GtTextStyles.labelMd.copyWith(color: c.textPrimary),
                ),
                const SizedBox(height: GtSpace.s1),
                Text(
                  'Kiểm tra thư mục Spam, Quảng cáo hoặc Cập nhật trong hộp thư. '
                  'Mã có hiệu lực $ttlMinutes phút.',
                  style: GtTextStyles.bodySm.copyWith(color: c.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
