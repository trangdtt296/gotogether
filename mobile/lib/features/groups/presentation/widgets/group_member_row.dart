import 'package:gotogether/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Một dòng thành viên (APP-15 STT 5, APP-16 STT 4): ảnh, tên, "(bạn)", nhãn trưởng nhóm.
class GroupMemberRow extends StatelessWidget {
  const GroupMemberRow({
    super.key,
    required this.name,
    required this.leader,
    required this.me,
    this.avatarUrl,
    this.trailing,
  });

  final String name;
  final String? avatarUrl;
  final bool leader;
  final bool me;

  /// Vd nút thao tác "…" của trưởng nhóm.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return MergeSemantics(
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Row(
          children: [
            GtAvatar(size: 40, url: avatarUrl, name: name),
            const SizedBox(width: GtSpace.s3),
            Expanded(
              child: Text.rich(
                TextSpan(
                  text: name,
                  children: [
                    if (me)
                      TextSpan(
                        text: ' (bạn)',
                        style: TextStyle(color: c.textSecondary),
                      ),
                  ],
                ),
                style: GtTextStyles.labelMd.copyWith(color: c.textPrimary),
              ),
            ),
            if (leader)
              const GtBadge(label: 'Trưởng nhóm', icon: GtIconName.star, tone: GtTone.warning),
            ?trailing,
          ],
        ),
      ),
    );
  }
}
