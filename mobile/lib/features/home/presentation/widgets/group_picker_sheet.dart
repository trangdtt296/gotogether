/// APP-46 Bảng chọn nhóm – docs/srs/APP-46.md
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/groups/domain/group_models.dart';
import 'package:gotogether/features/home/presentation/controllers/app46_group_picker_controller.dart';
import 'package:gotogether/features/system_status/presentation/controllers/system_overlay_controller.dart';
import 'package:material_ui/material_ui.dart';

/// Kết quả bảng chọn nhóm: một nhóm (AC-01), hoặc dòng tạo nhóm (AC-02). Đóng bảng là `null` (AC-03).
sealed class GroupPickResult {
  const GroupPickResult();
}

class GroupPicked extends GroupPickResult {
  const GroupPicked(this.group);

  final MyGroup group;
}

class CreateGroupPicked extends GroupPickResult {
  const CreateGroupPicked();
}

Future<GroupPickResult?> showGroupPickerSheet(
  BuildContext context, {
  required int? selectedGroupId,
}) => showGtBottomSheet<GroupPickResult>(
  context,
  title: 'Chọn nhóm',
  builder: (context) => _GroupPickerList(selectedGroupId: selectedGroupId),
);

class _GroupPickerList extends ConsumerWidget {
  const _GroupPickerList({required this.selectedGroupId});

  final int? selectedGroupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // E1: lỗi thì banner chung MSG-47-01 / 47-08, danh sách để rỗng (QĐ-15)
    ref.listenErrorBanner(
      groupPickerListProvider.select((s) => s.hasError ? ErrorBanner.fromError(s.error!) : null),
      onRetry: () => ref.refresh(groupPickerListProvider.future),
    );
    final state = ref.watch(groupPickerListProvider);
    final data = state.hasError ? null : state.asData?.value;
    final canCreate = data != null && (ref.watch(groupPickerCanCreateProvider).value ?? false);
    final c = context.gt;

    return Padding(
      padding: const EdgeInsets.only(bottom: GtSpace.s4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (state.isLoading && data == null) const _Skeleton(),
          // STT 2; BR-01: mỗi thành phố tối đa 1 nhóm
          for (final g in data?.groups ?? const <MyGroup>[]) ...[
            Semantics(
              selected: g.id == selectedGroupId,
              child: GtListTile(
                leading: GtGroupAvatar(url: g.avatarUrl, size: GtSize.avatar),
                title: g.name,
                subtitle: '${g.cityName} · Tuần này ${g.weekCompletedCount}/3',
                trailing: g.id == selectedGroupId
                    ? GtIcon(GtIconName.check, color: c.successText)
                    : const SizedBox.shrink(),
                onTap: () => Navigator.of(context).pop(GroupPicked(g)),
              ),
            ),
            const GtListDivider(indent: GtSpace.s4, endIndent: GtSpace.s4),
          ],
          if (canCreate)
            GtListTile(
              leading: GtIconTile(
                icon: GtIconName.plus,
                color: c.actionText,
                background: c.actionTint,
              ),
              title: 'Tạo nhóm ở thành phố khác',
              trailing: const SizedBox.shrink(),
              onTap: () => Navigator.of(context).pop(const CreateGroupPicked()),
            ),
        ],
      ),
    );
  }
}

/// Mục 10: bảng mở ngay với khung xương.
class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Đang tải',
    liveRegion: true,
    child: const Padding(
      padding: EdgeInsets.symmetric(horizontal: GtSpace.s4),
      child: Column(
        children: [
          GtSkeleton(height: 56, radius: GtRadius.md),
          SizedBox(height: GtSpace.s3),
          GtSkeleton(height: 56, radius: GtRadius.md),
        ],
      ),
    ),
  );
}
