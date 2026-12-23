import 'package:gotogether/design_system/theme/gt_theme.dart';
import 'package:gotogether/design_system/tokens/gt_tokens.g.dart';
import 'package:gotogether/design_system/widgets/gt_card.dart';
import 'package:gotogether/design_system/widgets/gt_icon.dart';
import 'package:gotogether/design_system/widgets/gt_icon_tile.dart';
import 'package:material_ui/material_ui.dart';

/// Bảng trượt từ đáy (design system · BottomSheet) cho lựa chọn nhanh: chọn nhóm (APP-46), chọn
/// thành phố, thao tác thành viên… Bo trên radius-xl, tay cầm 40×4, tiêu đề display-sm, cao tối đa
/// 70% màn hình, kéo xuống / bấm nền mờ để đóng. Không dùng cho form nhiều bước.
Future<T?> showGtBottomSheet<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
  bool dismissible = true,
}) {
  final c = context.gt;
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    // Mọi bảng phủ cả thanh tab. Bảng bắt buộc (vd đồng ý điều khoản mới) không đóng bằng cử chỉ
    isDismissible: dismissible,
    enableDrag: dismissible,
    useRootNavigator: true,
    showDragHandle: false,
    // Nền lấy từ bottomSheetTheme để đổi theo khi người dùng đổi bộ giao diện lúc bảng đang mở
    barrierColor: c.surfaceScrim,
    constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.7),
    sheetAnimationStyle: const AnimationStyle(
      duration: GtDurations.base,
      curve: GtEasing.decelerate,
      reverseCurve: GtEasing.accelerate,
    ),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(GtRadius.xl)),
    ),
    builder: (context) => PopScope(
      canPop: dismissible,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: GtSpace.s3, bottom: GtSpace.s2),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: context.gt.borderDefault,
                borderRadius: BorderRadius.circular(GtRadius.pill),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(GtSpace.s4, GtSpace.s2, GtSpace.s4, GtSpace.s3),
            child: Text(
              title,
              style: GtTextStyles.displaySm.copyWith(color: context.gt.textPrimary),
            ),
          ),
          Flexible(
            child: SafeArea(top: false, child: SingleChildScrollView(child: builder(context))),
          ),
        ],
      ),
    ),
  );
}

/// Một lựa chọn trong sheet, cùng kiểu với bảng "Thêm nhóm": icon trong ô màu, đường kẻ chừa lề;
/// lựa chọn đang dùng có dấu ✓. [destructive] = màu danger (vẫn phải qua dialog xác nhận).
/// Không có [icon] là nút phụ (vd "Hủy"): chữ xám ở giữa.
class GtSheetOption extends StatelessWidget {
  const GtSheetOption({
    super.key,
    required this.label,
    required this.onTap,
    this.selected = false,
    this.destructive = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onTap;
  final bool selected;
  final bool destructive;
  final GtIconName? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    if (icon == null) {
      return InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          margin: const EdgeInsets.only(bottom: GtSpace.s2),
          alignment: Alignment.center,
          child: Text(label, style: GtTextStyles.labelLg.copyWith(color: c.textSecondary)),
        ),
      );
    }
    final (foreground, background) = destructive
        ? (c.dangerText, c.dangerTint)
        : switch (icon) {
            GtIconName.image => (c.infoText, c.infoTint),
            GtIconName.star => (c.warningText, c.warningTint),
            _ => (c.actionText, c.actionTint),
          };
    return Semantics(
      selected: selected,
      button: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GtListTile(
            title: label,
            leading: GtIconTile(icon: icon!, color: foreground, background: background),
            trailing: selected
                ? GtIcon(GtIconName.check, color: c.successText)
                : const SizedBox.shrink(),
            onTap: onTap,
          ),
          const GtListDivider(indent: GtSpace.s4, endIndent: GtSpace.s4),
        ],
      ),
    );
  }
}
