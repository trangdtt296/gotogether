import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/home/domain/home_models.dart';
import 'package:gotogether/features/home/presentation/widgets/group_cards.dart';
import 'package:material_ui/material_ui.dart';

/// Kết quả bảng chọn nhóm (STT 14, A2): một nhóm, hoặc "Tạo nhóm mới".
sealed class GroupPickResult {
  const GroupPickResult();
}

class GroupPicked extends GroupPickResult {
  const GroupPicked(this.group);

  final HomeGroup group;
}

class CreateGroupPicked extends GroupPickResult {
  const CreateGroupPicked();
}

/// STT 14: danh sách nhóm của người dùng (ảnh, tên, số thành viên), dấu chọn ở nhóm đang chọn,
/// dòng cuối "Tạo nhóm mới".
Future<GroupPickResult?> showGroupPickerSheet(
  BuildContext context, {
  required List<HomeGroup> groups,
  required int? selectedGroupId,
}) {
  return showGtBottomSheet<GroupPickResult>(
    context,
    title: 'Đổi nhóm',
    builder: (context) {
      final c = context.gt;
      return Flexible(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.only(bottom: GtSpace.s4),
          children: [
            for (final g in groups)
              GtListTile(
                leading: GroupAvatar(avatarUrl: g.avatarUrl, size: GtSize.avatar),
                title: g.name,
                subtitle: '${g.city.name}, ${g.memberCount}/${g.maxMembers} thành viên',
                trailing: g.id == selectedGroupId
                    ? GtIcon(GtIconName.check, color: c.successText)
                    : const SizedBox.shrink(),
                onTap: () => Navigator.of(context).pop(GroupPicked(g)),
              ),
            GtSheetOption(
              icon: GtIconName.plus,
              label: 'Tạo nhóm mới',
              onTap: () => Navigator.of(context).pop(const CreateGroupPicked()),
            ),
          ],
        ),
      );
    },
  );
}
