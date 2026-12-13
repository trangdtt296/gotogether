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
    return Row(
      children: [
        Expanded(
          child: Text(
            'Nhiệm vụ tuần này',
            style: GtTextStyles.displaySm.copyWith(color: c.textPrimary),
          ),
        ),
        if (weekEndsAt case final endsAt?)
          WeekCountdownChip(weekEndsAt: endsAt, clockOffset: clockOffset),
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
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: GtSpace.s2),
      decoration: BoxDecoration(
        color: c.dangerTint,
        borderRadius: BorderRadius.circular(GtRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GtIcon(GtIconName.clock, size: 14, color: c.dangerText),
          const SizedBox(width: GtSpace.s1),
          Text(text, style: GtTextStyles.caption.copyWith(color: c.dangerText)),
        ],
      ),
    );
  }
}

/// Khu nhiệm vụ: 3 thẻ theo thứ tự Dễ, Vừa, Khó (BR-02), hoặc MSG-07-02 / MSG-07-05 (V-01).
class MissionList extends StatelessWidget {
  const MissionList({
    super.key,
    required this.missions,
    required this.status,
    required this.cityName,
    required this.showCompleted,
    required this.onMissionTap,
  });

  final List<HomeMission> missions;
  final MissionAreaStatus status;
  final String cityName;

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
        // E3: thiếu nhiệm vụ → MSG-07-05; nhiệm vụ đã có vẫn hiện, ô thiếu là khối trống
        if (status == MissionAreaStatus.incomplete) ...[
          _MissionNotice(msgCode: MsgCode.MSG_07_05, params: {'thành phố': cityName}),
          const SizedBox(height: GtSpace.s2),
        ],
        for (final d in GtDifficulty.values) ...[
          if (byDifficulty[d] case final mission?)
            MissionCard(
              mission: mission,
              showCompleted: showCompleted,
              onTap: () => onMissionTap(mission),
            )
          else
            const _EmptySlot(),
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
                      GtIcon(GtIconName.pin, size: 14, color: c.brandCoral),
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

/// Ô nhiệm vụ còn thiếu (E3 bước 2).
class _EmptySlot extends StatelessWidget {
  const _EmptySlot();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 96,
      decoration: BoxDecoration(
        color: context.gt.surfaceSunken,
        borderRadius: BorderRadius.circular(GtRadius.md),
      ),
    );
  }
}

/// MSG-07-02 / MSG-07-05: thông báo thay khu nhiệm vụ (bảng Thông báo).
class _MissionNotice extends StatelessWidget {
  const _MissionNotice({required this.msgCode, this.params = const {}});

  final String msgCode;
  final Map<String, dynamic> params;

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
                Text(
                  fillMsgParams(msg.body, params),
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

/// Khung chờ (luồng chính bước 2): khối xám ở vị trí thẻ nhóm và 3 thẻ nhiệm vụ.
class HomeSkeleton extends StatelessWidget {
  const HomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Đang tải',
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GtSkeleton(width: 120, height: GtSize.touchMin, radius: GtRadius.pill),
              Spacer(),
              GtSkeleton(width: GtSize.touchMin, height: GtSize.touchMin, radius: GtRadius.pill),
            ],
          ),
          SizedBox(height: GtSpace.s3),
          GtSkeleton.text(width: 200, height: 28),
          SizedBox(height: GtSpace.s4),
          GtSkeleton(height: 104, radius: GtRadius.md),
          SizedBox(height: GtSpace.s6),
          GtSkeleton.text(width: 160, height: 22),
          SizedBox(height: GtSpace.s3),
          GtSkeleton(height: 96, radius: GtRadius.md),
          SizedBox(height: GtSpace.s2),
          GtSkeleton(height: 96, radius: GtRadius.md),
          SizedBox(height: GtSpace.s2),
          GtSkeleton(height: 96, radius: GtRadius.md),
        ],
      ),
    );
  }
}
