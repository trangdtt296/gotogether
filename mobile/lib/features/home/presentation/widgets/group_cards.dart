import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/home/domain/home_models.dart';
import 'package:material_ui/material_ui.dart';

/// Thẻ nhóm đang chọn (STT 4) kèm nút "Đổi nhóm" (STT 5) và tiến độ tuần (STT 6).
class GroupCard extends StatelessWidget {
  const GroupCard({
    super.key,
    required this.group,
    required this.completedCount,
    required this.weekPoints,
    required this.canSwitch,
    required this.onTap,
    required this.onSwitch,
  });

  final HomeGroup group;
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
              GroupAvatar(avatarUrl: group.avatarUrl),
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
                      '${group.city.name}, ${group.memberCount}/${group.maxMembers} thành viên',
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

/// BR-12: ảnh nhóm; chưa có ảnh thì biểu tượng nhóm trên nền màu của nhóm.
class GroupAvatar extends StatelessWidget {
  const GroupAvatar({super.key, this.avatarUrl, this.size = 44});

  final String? avatarUrl;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final radius = BorderRadius.circular(size * 0.3);
    final url = avatarUrl;
    return ClipRRect(
      borderRadius: radius,
      child: SizedBox.square(
        dimension: size,
        child: url == null
            ? ColoredBox(
                color: c.action,
                child: Center(
                  child: GtIcon(GtIconName.group, size: size / 2, color: c.textOnBrand),
                ),
              )
            : Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => ColoredBox(color: c.surfaceSunken),
              ),
      ),
    );
  }
}

/// Nút "Đổi nhóm" (STT 5): chip nhỏ có mũi tên xuống, vùng chạm 44.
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
        child: SizedBox(
          height: GtSize.touchMin,
          child: Center(
            child: Container(
              height: 32,
              padding: const EdgeInsets.only(left: GtSpace.s2, right: GtSpace.s1),
              decoration: BoxDecoration(
                color: c.surfaceSunken,
                borderRadius: BorderRadius.circular(GtRadius.sm),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Đổi nhóm', style: GtTextStyles.caption.copyWith(color: c.textPrimary)),
                  RotatedBox(
                    quarterTurns: 1,
                    child: GtIcon(GtIconName.chevronRight, size: 16, color: c.textPrimary),
                  ),
                ],
              ),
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
    return Semantics(
      label: 'Tiến độ tuần: $label',
      excludeSemantics: true,
      child: Row(
        children: [
          for (var i = 0; i < 3; i++) ...[
            if (i > 0) const SizedBox(width: GtSpace.s1),
            Expanded(
              child: AnimatedContainer(
                duration: GtDurations.base,
                height: 6,
                decoration: BoxDecoration(
                  color: i < completedCount ? c.success : c.surfaceSunken,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ],
          const SizedBox(width: GtSpace.s2),
          Text(label, style: GtTextStyles.caption.copyWith(color: c.textPrimary)),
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
    required this.status,
    required this.canSwitch,
    required this.onSwitch,
    required this.onCreate,
    required this.onJoin,
  });

  final String cityName;
  final NoGroupStatus status;
  final bool canSwitch;
  final VoidCallback onSwitch;
  final VoidCallback? onCreate;
  final VoidCallback? onJoin;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final pending = status == NoGroupStatus.pendingApproval;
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
            // BR-04: có nhóm ở thành phố khác thì nút chữ "Đổi nhóm" nằm phía trên 2 nút chính
            if (canSwitch)
              Align(
                alignment: Alignment.centerLeft,
                child: GtButton.ghost(label: 'Đổi nhóm', onPressed: onSwitch),
              ),
            if (!pending) ...[
              SizedBox(height: canSwitch ? GtSpace.s1 : GtSpace.s3),
              Row(
                children: [
                  Expanded(
                    child: GtButton(label: 'Tạo nhóm', onPressed: onCreate),
                  ),
                  const SizedBox(width: GtSpace.s2),
                  Expanded(
                    child: GtButton.secondary(label: 'Nhập mã nhóm', onPressed: onJoin),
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
