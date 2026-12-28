import 'dart:async';

import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/home/domain/home_models.dart';
import 'package:gotogether/features/home/domain/week_countdown.dart';
import 'package:material_ui/material_ui.dart';

/// Tiêu đề "Nhiệm vụ tuần này" và đồng hồ đếm ngược (STT 7).
class MissionSectionHeader extends StatelessWidget {
  const MissionSectionHeader({super.key, required this.weekEndsAt, required this.clockOffset});

  /// `null` khi đang ngoài mùa: không có đồng hồ.
  final DateTime? weekEndsAt;
  final Duration clockOffset;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Màn hẹp hoặc chữ hệ thống lớn: đồng hồ xuống dòng riêng, không ép tiêu đề
        SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: GtSpace.s2,
            runSpacing: GtSpace.s1,
            children: [
              Text(
                'Nhiệm vụ tuần này',
                style: GtTextStyles.displaySm.copyWith(color: c.textPrimary),
              ),
              if (weekEndsAt case final endsAt?)
                WeekCountdownChip(weekEndsAt: endsAt, clockOffset: clockOffset),
            ],
          ),
        ),
        const SizedBox(height: GtSpace.s1),
        Text(
          'Mỗi tuần 3 nhiệm vụ: Dễ, Vừa, Khó',
          style: GtTextStyles.bodySm.copyWith(color: c.textSecondary),
        ),
      ],
    );
  }
}

/// STT 7, BR-03: nhãn "Còn x ngày y giờ" / "Còn x giờ y phút", cập nhật mỗi phút.
class WeekCountdownChip extends StatefulWidget {
  const WeekCountdownChip({super.key, required this.weekEndsAt, required this.clockOffset});

  final DateTime weekEndsAt;

  /// Giờ máy chủ trừ giờ máy (mục 12).
  final Duration clockOffset;

  @override
  State<WeekCountdownChip> createState() => _WeekCountdownChipState();
}

class _WeekCountdownChipState extends State<WeekCountdownChip> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(minutes: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final serverNow = DateTime.now().add(widget.clockOffset);
    final text = formatWeekCountdown(widget.weekEndsAt.difference(serverNow));
    return Container(
      constraints: const BoxConstraints(minHeight: 28),
      padding: const EdgeInsets.symmetric(horizontal: GtSpace.s2, vertical: 2),
      decoration: BoxDecoration(
        color: c.dangerTint,
        borderRadius: BorderRadius.circular(GtRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GtIcon(GtIconName.clock, size: 14, color: c.dangerText),
          const SizedBox(width: GtSpace.s1),
          Flexible(
            child: Text(text, style: GtTextStyles.caption.copyWith(color: c.dangerText)),
          ),
        ],
      ),
    );
  }
}

/// Khu nhiệm vụ: luôn 3 ô theo thứ tự Dễ, Vừa, Khó (BR-02), hoặc MSG-07-02 (V-01).
class MissionList extends StatelessWidget {
  const MissionList({
    super.key,
    required this.missions,
    required this.status,
    required this.points,
    required this.showCompleted,
    required this.onMissionTap,
  });

  final List<HomeMission> missions;
  final MissionAreaStatus status;
  final HomeMissionPoints points;

  /// A3 bước 3: chưa có nhóm thì không hiện dấu "Đã xong".
  final bool showCompleted;
  final ValueChanged<HomeMission> onMissionTap;

  @override
  Widget build(BuildContext context) {
    // A6: giao tuần, máy chủ chưa trả nhiệm vụ mới → MSG-07-02 thay cả khu nhiệm vụ
    if (status == MissionAreaStatus.weekRollover) {
      return const _MissionNotice(msgCode: MsgCode.MSG_07_02);
    }
    final byDifficulty = {for (final m in missions) m.difficulty: m};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // E3: mức nào chưa có nhiệm vụ thì ô đó ghi chữ
        for (final d in GtDifficulty.values) ...[
          if (byDifficulty[d] case final mission?)
            MissionCard(
              mission: mission,
              showCompleted: showCompleted,
              onTap: () => onMissionTap(mission),
            )
          else
            _MissingMissionCard(difficulty: d, points: points.of(d)),
          const SizedBox(height: GtSpace.s2),
        ],
      ],
    );
  }
}

/// Thẻ nhiệm vụ (STT 8, BR-06).
class MissionCard extends StatelessWidget {
  const MissionCard({
    super.key,
    required this.mission,
    required this.showCompleted,
    required this.onTap,
  });

  final HomeMission mission;
  final bool showCompleted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final done = showCompleted && mission.completed;
    // Nhãn "Tài trợ" (BR-06) chưa hiện ở MVP: nhà tài trợ phát triển sau (quyết định 04/12/2026).
    return Semantics(
      label:
          '${mission.difficulty.label} cộng ${mission.points} điểm, ${mission.title}, '
          '${mission.place}${done ? ', đã xong' : ''}',
      button: true,
      excludeSemantics: true,
      child: GtCard(
        onTap: onTap,
        padding: const EdgeInsets.fromLTRB(GtSpace.s4, GtSpace.s3, GtSpace.s3, GtSpace.s3),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GtDifficultyBadge(difficulty: mission.difficulty, points: '+${mission.points}'),
                  const SizedBox(height: GtSpace.s2),
                  Text(
                    mission.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GtTextStyles.labelMd.copyWith(color: c.textPrimary),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      GtIcon(GtIconName.pin, size: 14, color: c.actionText),
                      const SizedBox(width: GtSpace.s1),
                      Expanded(
                        child: Text(
                          mission.place,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GtTextStyles.caption.copyWith(color: c.textSecondary),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: GtSpace.s2),
            if (done)
              const _DoneStamp()
            else
              GtIcon(GtIconName.chevronRight, size: GtSize.iconSm, color: c.textMuted),
          ],
        ),
      ),
    );
  }
}

/// E3: ô của mức chưa có nhiệm vụ. Viền nét đứt, không mũi tên để thấy là không bấm được.
class _MissingMissionCard extends StatelessWidget {
  const _MissingMissionCard({required this.difficulty, required this.points});

  final GtDifficulty difficulty;
  final int points;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return MergeSemantics(
      child: CustomPaint(
        painter: _DashedBorderPainter(color: c.textMuted),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(GtSpace.s4, GtSpace.s3, GtSpace.s4, GtSpace.s3),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GtDifficultyBadge(difficulty: difficulty, points: '+$points'),
              const SizedBox(height: GtSpace.s2),
              Text(
                'Chưa có nhiệm vụ ${difficulty.label} tuần này',
                style: GtTextStyles.labelMd.copyWith(color: c.textSecondary),
              ),
              const SizedBox(height: 2),
              Text(
                'Đang cập nhật, bạn quay lại sau nhé.',
                style: GtTextStyles.caption.copyWith(color: c.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const dash = 6.0;
    const gap = 5.0;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final border = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(1),
          const Radius.circular(GtRadius.md),
        ),
      );
    for (final metric in border.computeMetrics()) {
      for (var start = 0.0; start < metric.length; start += dash + gap) {
        canvas.drawPath(metric.extractPath(start, start + dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter old) => old.color != color;
}

/// Dấu "Đã xong" dạng con tem nghiêng nhẹ.
class _DoneStamp extends StatelessWidget {
  const _DoneStamp();

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return Transform.rotate(
      angle: -0.14,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: c.success, width: 2.5),
            ),
            child: Center(
              child: GtIcon(GtIconName.check, size: GtSize.iconSm, color: c.success),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Đã xong',
            style: GtTextStyles.overline.copyWith(letterSpacing: 0, color: c.successText),
          ),
        ],
      ),
    );
  }
}

/// MSG-07-02: thông báo thay khu nhiệm vụ (bảng Thông báo).
class _MissionNotice extends StatelessWidget {
  const _MissionNotice({required this.msgCode});

  final String msgCode;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final msg = msgInfo(msgCode);
    return Container(
      padding: const EdgeInsets.all(GtSpace.s4),
      decoration: BoxDecoration(
        color: c.infoTint,
        borderRadius: BorderRadius.circular(GtRadius.md),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GtIcon(GtIconName.clock, color: c.infoText),
          const SizedBox(width: GtSpace.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(msg.title, style: GtTextStyles.labelMd.copyWith(color: c.textPrimary)),
                const SizedBox(height: 2),
                Text(msg.body, style: GtTextStyles.bodySm.copyWith(color: c.textSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Khung chờ (luồng chính bước 2): dựng đúng hình thẻ nhóm và 3 thẻ nhiệm vụ để khi có dữ liệu
/// bố cục không nhảy.
class HomeSkeleton extends StatelessWidget {
  const HomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Đang tải',
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Nút thành phố, chuông, lời chào
          Row(
            children: [
              GtSkeleton(width: 120, height: GtSize.touchMin, radius: GtRadius.pill),
              Spacer(),
              GtSkeleton(width: GtSize.touchMin, height: GtSize.touchMin, radius: GtRadius.pill),
            ],
          ),
          SizedBox(height: GtSpace.s3),
          Align(alignment: Alignment.centerLeft, child: GtSkeleton.text(width: 200, height: 28)),
          SizedBox(height: GtSpace.s4),
          _GroupCardSkeleton(),
          SizedBox(height: GtSpace.s6),
          Align(alignment: Alignment.centerLeft, child: GtSkeleton.text(width: 180, height: 22)),
          SizedBox(height: GtSpace.s3),
          _MissionCardSkeleton(titleWidth: 220),
          SizedBox(height: GtSpace.s2),
          _MissionCardSkeleton(titleWidth: 180),
          SizedBox(height: GtSpace.s2),
          _MissionCardSkeleton(titleWidth: 200),
        ],
      ),
    );
  }
}

/// Ảnh nhóm, tên, dòng phụ, thanh 3 đoạn tiến độ tuần.
class _GroupCardSkeleton extends StatelessWidget {
  const _GroupCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return const GtCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GtSkeleton(width: GtSize.avatar, height: GtSize.avatar, radius: GtRadius.pill),
              SizedBox(width: GtSpace.s3),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GtSkeleton.text(width: 140),
                  SizedBox(height: GtSpace.s2),
                  GtSkeleton.text(width: 180, height: 12),
                ],
              ),
            ],
          ),
          SizedBox(height: GtSpace.s4),
          Row(
            children: [
              Expanded(child: GtSkeleton(height: 8, radius: GtRadius.pill)),
              SizedBox(width: GtSpace.s1),
              Expanded(child: GtSkeleton(height: 8, radius: GtRadius.pill)),
              SizedBox(width: GtSpace.s1),
              Expanded(child: GtSkeleton(height: 8, radius: GtRadius.pill)),
            ],
          ),
          SizedBox(height: GtSpace.s3),
          GtSkeleton.text(width: 160, height: 12),
        ],
      ),
    );
  }
}

/// Nhãn độ khó, tên nhiệm vụ, địa điểm, mũi tên.
class _MissionCardSkeleton extends StatelessWidget {
  const _MissionCardSkeleton({required this.titleWidth});

  final double titleWidth;

  @override
  Widget build(BuildContext context) {
    return GtCard(
      padding: const EdgeInsets.fromLTRB(GtSpace.s4, GtSpace.s3, GtSpace.s3, GtSpace.s3),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const GtSkeleton(width: 72, height: 24, radius: GtRadius.pill),
                const SizedBox(height: GtSpace.s2),
                GtSkeleton.text(width: titleWidth),
                const SizedBox(height: GtSpace.s2),
                const GtSkeleton.text(width: 120, height: 12),
              ],
            ),
          ),
          const SizedBox(width: GtSpace.s2),
          const GtSkeleton(width: GtSize.iconSm, height: GtSize.iconSm, radius: GtRadius.pill),
        ],
      ),
    );
  }
}
