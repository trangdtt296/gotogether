import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/groups/domain/group_models.dart';
import 'package:material_ui/material_ui.dart';

/// MSG-16-07: chọn trưởng nhóm kế nhiệm, dùng cho APP-16 (A6) và APP-14 (A4). Trả mã người được chọn,
/// `null` khi hủy.
Future<int?> showSuccessorDialog(BuildContext context, List<ManagedMember> others) {
  final info = msgInfo(MsgCode.MSG_16_07);
  int? selected;
  return showDialog<int>(
    context: context,
    barrierColor: context.gt.surfaceScrim,
    builder: (context) => StatefulBuilder(
      builder: (context, setDialogState) => GtDialogCard.centered(
        icon: GtIconName.group,
        tone: GtTone.warning,
        title: info.title,
        body: Column(
          children: [
            Text(info.body),
            const SizedBox(height: GtSpace.s3),
            for (final m in others)
              GtRadio<int>(
                value: m.userId,
                groupValue: selected,
                onChanged: (v) => setDialogState(() => selected = v),
                label: Row(
                  children: [
                    GtAvatar(size: 32, url: m.avatarUrl, name: m.name),
                    const SizedBox(width: GtSpace.s2),
                    Expanded(child: Text(m.name, textAlign: TextAlign.start)),
                  ],
                ),
              ),
          ],
        ),
        primary: GtButton.destructive(
          label: info.buttonLabels.last,
          onPressed: selected == null ? null : () => Navigator.of(context).pop(selected),
        ),
        secondary: GtButton.secondary(
          label: info.buttonLabels.first,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
    ),
  );
}
