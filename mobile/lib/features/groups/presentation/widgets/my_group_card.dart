import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/groups/domain/group_models.dart';
import 'package:material_ui/material_ui.dart';

/// Thẻ nhóm (STT 4, 5; BR-03, BR-04). Cả thẻ bấm được; 3 ô số chỉ để xem.
class MyGroupCard extends StatelessWidget {
  const MyGroupCard({super.key, required this.group, required this.onTap});

  final MyGroup group;
  final VoidCallback onTap;

  /// "#8" (thành phố đã ghi ở thẻ); nhóm chưa có điểm hiện "–" (BR-04).
  static String rankOf(MyGroup g) => g.rank == null ? '–' : '#${g.rank}';

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final members = '${group.memberCount} thành viên${group.leader ? ', bạn là trưởng nhóm' : ''}';
    return GtCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              GtGroupAvatar(seed: group.id, url: group.avatarUrl, size: 56),
              const SizedBox(width: GtSpace.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      group.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GtTextStyles.labelLg.copyWith(color: c.textPrimary),
                    ),
                    Text(members, style: GtTextStyles.bodySm.copyWith(color: c.textSecondary)),
                    // BR-03: thẻ ghi thành phố của nhóm
                    Text(
                      group.cityName,
                      style: GtTextStyles.caption.copyWith(color: c.textSecondary),
                    ),
                  ],
                ),
              ),
              GtIcon(GtIconName.chevronRight, size: GtSize.iconSm, color: c.textMuted),
            ],
          ),
          const SizedBox(height: GtSpace.s3),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _Stat(label: 'Tuần này', value: '${group.weekCompletedCount}/3'),
                ),
                const SizedBox(width: GtSpace.s2),
                Expanded(
                  child: _Stat(label: 'Điểm mùa', value: '${group.seasonPoints}'),
                ),
                const SizedBox(width: GtSpace.s2),
                Expanded(
                  child: _Stat(label: 'Hạng', value: rankOf(group)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return MergeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          // Xám nhạt để tách khỏi nền kem của màn hình
          color: c.textDisabled.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(GtRadius.sm),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: GtSpace.s3, vertical: GtSpace.s2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: GtTextStyles.caption.copyWith(color: c.textSecondary)),
              Text(value, style: GtTextStyles.labelMd.copyWith(color: c.textPrimary)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Thẻ nhóm đã gửi yêu cầu tham gia, chờ trưởng nhóm duyệt (APP-14 bước 5): giống thẻ nhóm nhưng
/// không bấm được, thay 3 ô số bằng dải vàng "Đang chờ trưởng nhóm duyệt".
class PendingGroupCard extends StatelessWidget {
  const PendingGroupCard({super.key, required this.request});

  final PendingRequest request;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return GtCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              GtGroupAvatar(seed: request.groupId, url: request.avatarUrl, size: 56),
              const SizedBox(width: GtSpace.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      request.groupName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GtTextStyles.labelLg.copyWith(color: c.textPrimary),
                    ),
                    Text(
                      '${request.memberCount} thành viên',
                      style: GtTextStyles.bodySm.copyWith(color: c.textSecondary),
                    ),
                    Text(
                      request.cityName,
                      style: GtTextStyles.caption.copyWith(color: c.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: GtSpace.s3),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: GtSpace.s3, vertical: GtSpace.s3),
            decoration: BoxDecoration(
              color: c.warningTint,
              borderRadius: BorderRadius.circular(GtRadius.sm),
            ),
            child: Row(
              children: [
                GtIcon(GtIconName.clock, size: GtSize.iconSm, color: c.warningText),
                const SizedBox(width: GtSpace.s2),
                Expanded(
                  child: Text(
                    'Đang chờ trưởng nhóm duyệt',
                    style: GtTextStyles.labelMd.copyWith(color: c.warningText),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Khung chờ tải, cùng kích thước thẻ nhóm để bố cục không nhảy.
class MyGroupsSkeleton extends StatelessWidget {
  const MyGroupsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Đang tải',
      liveRegion: true,
      child: const Column(
        children: [
          GtSkeleton(height: 156, radius: GtRadius.md),
          SizedBox(height: GtSpace.s3),
          GtSkeleton(height: 156, radius: GtRadius.md),
          SizedBox(height: GtSpace.s3),
          GtSkeleton(height: 156, radius: GtRadius.md),
        ],
      ),
    );
  }
}
