import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/permissions/app_permissions.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Thẻ quyền của APP-06 (STT 4–6): biểu tượng, tên quyền, lý do, rồi nút / nhãn trạng thái theo
/// BR-06. Trình đọc màn hình đọc tên quyền, lý do và trạng thái (mục 11).
class PermissionCard extends StatelessWidget {
  const PermissionCard({
    super.key,
    required this.icon,
    required this.tone,
    required this.title,
    required this.description,
    required this.state,
    required this.onAllow,
    required this.onOpenSettings,
    this.loading = false,
    this.requesting = false,
  });

  final GtIconName icon;
  final GtTone tone;
  final String title;
  final String description;
  final AppPermissionState state;

  /// Đang đọc trạng thái lần đầu: chưa hiện nút / nhãn.
  final bool loading;

  /// Hộp thoại hệ điều hành của quyền này đang mở.
  final bool requesting;
  final VoidCallback? onAllow;
  final VoidCallback? onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final colors = gtToneColors(c, tone);
    return Container(
      padding: const EdgeInsets.all(GtSpace.s4),
      decoration: BoxDecoration(
        color: c.surfaceCard,
        borderRadius: BorderRadius.circular(GtRadius.lg),
        border: Border.all(color: c.borderDefault),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: Container(
              width: GtSize.controlMd,
              height: GtSize.controlMd,
              decoration: BoxDecoration(
                color: colors.tint,
                borderRadius: BorderRadius.circular(GtRadius.md),
              ),
              child: Center(child: GtIcon(icon, color: colors.text)),
            ),
          ),
          const SizedBox(width: GtSpace.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: GtTextStyles.labelLg.copyWith(color: c.textPrimary)),
                const SizedBox(height: GtSpace.s1),
                Text(description, style: GtTextStyles.bodySm.copyWith(color: c.textSecondary)),
                const SizedBox(height: GtSpace.s3),
                if (loading)
                  const GtSkeleton(height: GtSize.controlSm, width: 112)
                else
                  _status(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _status(BuildContext context) {
    final c = context.gt;
    switch (state) {
      case AppPermissionState.notAsked:
        // AC-01: nút "Cho phép"
        return Semantics(
          hint: 'Quyền $title chưa được cấp',
          child: SizedBox(
            width: 140,
            child: GtButton(label: 'Cho phép', isLoading: requesting, onPressed: onAllow),
          ),
        );
      case AppPermissionState.granted:
        // MSG-06-01
        return Semantics(
          liveRegion: true,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              GtIcon(GtIconName.check, size: GtSize.iconSm, color: c.successText),
              const SizedBox(width: GtSpace.s1),
              Text(
                msgBody(MsgCode.MSG_06_01),
                style: GtTextStyles.labelMd.copyWith(color: c.successText),
              ),
            ],
          ),
        );
      case AppPermissionState.denied:
      case AppPermissionState.approximate:
        // MSG-06-02 / MSG-06-03 + "Mở Cài đặt" (AC-02)
        final info = msgInfo(
          state == AppPermissionState.denied ? MsgCode.MSG_06_02 : MsgCode.MSG_06_03,
        );
        return Wrap(
          spacing: GtSpace.s3,
          runSpacing: GtSpace.s2,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Semantics(
              liveRegion: true,
              child: Text(info.body, style: GtTextStyles.labelMd.copyWith(color: c.dangerText)),
            ),
            GtButton.secondary(
              label: info.buttonLabels.first,
              expand: false,
              onPressed: onOpenSettings,
            ),
          ],
        );
    }
  }
}
