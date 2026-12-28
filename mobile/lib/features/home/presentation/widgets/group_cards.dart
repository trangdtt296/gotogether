import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/home/domain/home_models.dart';
import 'package:material_ui/material_ui.dart';

/// Thẻ nhóm đang chọn (STT 4) kèm nút "Đổi nhóm" (STT 5) và tiến độ tuần (STT 6).
class GroupCard extends StatelessWidget {
  const GroupCard({
    super.key,
    required this.group,
    required this.maxMembers,
    required this.completedCount,
    required this.weekPoints,
    required this.canSwitch,
    required this.onTap,
    required this.onSwitch,
  });

  final HomeGroup group;

  /// Số thành viên tối đa, đọc từ máy chủ (ADM-22).
  final int maxMembers;
  final int completedCount;
  final int weekPoints;
  final bool canSwitch;
  final VoidCallback? onTap;
  final VoidCallback onSwitch;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return GtCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(GtSpace.s4, GtSpace.s3, GtSpace.s3, GtSpace.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              GtGroupAvatar(seed: group.id, url: group.avatarUrl),
              const SizedBox(width: GtSpace.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      group.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GtTextStyles.labelMd.copyWith(color: c.textPrimary),
                    ),
                    Text(
                      '${group.city.name}, ${group.memberCount}/$maxMembers thành viên',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GtTextStyles.caption.copyWith(color: c.textSecondary),
                    ),
                  ],
                ),
              ),
              if (canSwitch) ...[
                const SizedBox(width: GtSpace.s2),
                SwitchGroupChip(onTap: onSwitch),
              ],
            ],
          ),
          const SizedBox(height: GtSpace.s3),
          WeekProgress(completedCount: completedCount, weekPoints: weekPoints),
        ],
      ),
    );
  }
}

/// Nút "Đổi nhóm" (STT 5): chỉ có biểu tượng hai mũi tên đổi chiều.
class SwitchGroupChip extends StatelessWidget {
  const SwitchGroupChip({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return Semantics(
      button: true,
      label: 'Đổi nhóm',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(GtRadius.sm),
        child: SizedBox.square(
          dimension: GtSize.touchMin,
          child: Center(
            child: Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: c.action,
                borderRadius: BorderRadius.circular(GtRadius.sm),
              ),
              child: GtIcon(GtIconName.swap, size: GtSize.iconSm, color: c.textOnBrand),
            ),
          ),
        ),
      ),
    );
  }
}

/// STT 6 / BR-05: thanh 3 đoạn + "x/3 nhiệm vụ, +y điểm".
class WeekProgress extends StatelessWidget {
  const WeekProgress({super.key, required this.completedCount, required this.weekPoints});

  final int completedCount;
  final int weekPoints;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final label = '$completedCount/3 nhiệm vụ, +$weekPoints điểm';
    final text = Text(label, style: GtTextStyles.caption.copyWith(color: c.textPrimary));
    // Chữ hệ thống lớn: chữ xuống dưới để thanh tiến độ không bị bóp
    final stacked = MediaQuery.textScalerOf(context).scale(10) > 13;
    return Semantics(
      label: 'Tiến độ tuần: $label',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (var i = 0; i < 3; i++) ...[
                if (i > 0) const SizedBox(width: GtSpace.s1),
                Expanded(
                  child: AnimatedContainer(
                    duration: GtDurations.base,
                    height: 6,
                    decoration: BoxDecoration(
                      color: i < completedCount
                          ? c.success
                          : c.textDisabled.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ],
              if (!stacked) ...[const SizedBox(width: GtSpace.s2), text],
            ],
          ),
          if (stacked) ...[const SizedBox(height: GtSpace.s2), text],
        ],
      ),
    );
  }
}

/// Thẻ "Bạn chưa có nhóm ở {thành phố}" (STT 11, A3, BR-04), thay cho STT 4, 5, 6.
class NoGroupCard extends StatelessWidget {
  const NoGroupCard({
    super.key,
    required this.cityName,
    required this.pending,
    required this.onCreate,
    required this.onJoin,
  });

  final String cityName;

  /// Đã gửi yêu cầu tham gia, chờ duyệt (GT-038).
  final bool pending;
  final VoidCallback? onCreate;
  final VoidCallback? onJoin;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.warningTint,
        borderRadius: BorderRadius.circular(GtRadius.lg),
      ),
      child: Padding(
        padding: const EdgeInsets.all(GtSpace.s4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Bạn chưa có nhóm ở $cityName',
              style: GtTextStyles.labelMd.copyWith(color: c.textPrimary),
            ),
            const SizedBox(height: GtSpace.s1),
            Text(
              // A3 bước 2 (GT-038): đã gửi yêu cầu tham gia, chờ duyệt
              pending
                  ? 'Đang chờ trưởng nhóm duyệt'
                  : 'Rủ bạn bè lập nhóm để bắt đầu làm nhiệm vụ.',
              style: GtTextStyles.bodySm.copyWith(color: c.textSecondary),
            ),
            if (!pending) ...[
              const SizedBox(height: GtSpace.s3),
              Row(
                children: [
                  Expanded(
                    child: GtButton(label: 'Tạo nhóm', compact: true, onPressed: onCreate),
                  ),
                  const SizedBox(width: GtSpace.s2),
                  Expanded(
                    child: GtButton.secondary(
                      label: 'Nhập mã nhóm',
                      compact: true,
                      onPressed: onJoin,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
