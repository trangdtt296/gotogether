import 'package:gotogether/design_system/theme/gt_theme.dart';
import 'package:gotogether/design_system/tokens/gt_tokens.g.dart';
import 'package:gotogether/design_system/widgets/gt_badge.dart';
import 'package:gotogether/design_system/widgets/gt_button.dart';
import 'package:gotogether/design_system/widgets/gt_icon.dart';
import 'package:material_ui/material_ui.dart';

/// Hộp thoại chặn luồng (design system · Dialog) – chỉ khi người dùng PHẢI quyết định: bảo trì /
/// bắt buộc cập nhật (APP-47), hành động phá hủy, rời nhóm… Lỗi mạng / máy chủ dùng banner.
/// Trả về true khi bấm nút chính, false khi bấm nút phụ, null khi đóng bằng nút quay lại.
Future<bool?> showGtDialog(
  BuildContext context, {
  required String title,
  required String body,
  required String confirmLabel,
  String? cancelLabel,
  GtIconName icon = GtIconName.bell,
  GtTone tone = GtTone.info,
  bool destructive = false,
  bool barrierDismissible = false,

  /// Hai nút cùng một hàng (hỏi Có / Không): nút phụ bên trái, nút chính bên phải.
  bool sideBySide = false,
}) {
  return showGeneralDialog<bool>(
    context: context,
    barrierDismissible: barrierDismissible && !destructive,
    barrierLabel: 'Đóng hộp thoại',
    barrierColor: context.gt.surfaceScrim,
    transitionDuration: context.gtReduceMotion ? GtDurations.micro : GtDurations.slow,
    transitionBuilder: (context, animation, _, child) {
      final curved = CurvedAnimation(parent: animation, curve: GtEasing.decelerate);
      if (context.gtReduceMotion) return FadeTransition(opacity: curved, child: child);
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.96, end: 1).animate(curved),
          child: child,
        ),
      );
    },
    pageBuilder: (context, _, _) => GtDialogCard.centered(
      icon: icon,
      tone: destructive ? GtTone.danger : tone,
      sideBySide: sideBySide,
      title: title,
      body: Text(body),
      primary: destructive
          ? GtButton.destructive(
              label: confirmLabel,
              onPressed: () => Navigator.of(context).pop(true),
            )
          : GtButton(label: confirmLabel, onPressed: () => Navigator.of(context).pop(true)),
      secondary: cancelLabel == null
          ? null
          : GtButton.secondary(
              label: cancelLabel,
              onPressed: () => Navigator.of(context).pop(false),
            ),
    ),
  );
}

/// Thân hộp thoại: bo radius-xl, padding space-5, icon tròn 56 nền *-tint, tiêu đề display-md,
/// nội dung body-lg text-secondary (cuộn bên trong khi dài), nút xếp dọc – nút chính ở trên.
/// Dùng trực tiếp khi hộp thoại do state quyết định (vd overlay APP-47) thay vì showGtDialog.
class GtDialogCard extends StatelessWidget {
  const GtDialogCard({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    required this.primary,
    this.secondary,
    this.footer,
    this.tone = GtTone.info,
    this.sideBySide = false,
  });

  /// Canh giữa màn hình, rộng = màn hình − 32, cao tối đa 80%.
  static Widget centered({
    required GtIconName icon,
    required String title,
    required Widget body,
    required Widget primary,
    Widget? secondary,
    Widget? footer,
    GtTone tone = GtTone.info,
    bool sideBySide = false,
  }) => Center(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: GtSpace.s4, vertical: GtSpace.s6),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: GtDialogCard(
          icon: icon,
          title: title,
          body: body,
          primary: primary,
          secondary: secondary,
          footer: footer,
          tone: tone,
          sideBySide: sideBySide,
        ),
      ),
    ),
  );

  final GtIconName icon;
  final String title;
  final Widget body;
  final Widget primary;
  final Widget? secondary;

  /// Dòng chú thích nhỏ dưới các nút (vd lỗi khi thử lại).
  final Widget? footer;
  final GtTone tone;
  final bool sideBySide;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final t = gtToneColors(c, tone);
    final maxHeight = MediaQuery.sizeOf(context).height * 0.8;
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: title,
      child: Material(
        color: c.surfaceCard,
        borderRadius: BorderRadius.circular(GtRadius.xl),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: Padding(
            padding: const EdgeInsets.all(GtSpace.s5),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: t.tint, shape: BoxShape.circle),
                  child: GtIcon(icon, size: GtSize.iconLg, color: t.text),
                ),
                const SizedBox(height: GtSpace.s4),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: GtTextStyles.displayMd.copyWith(color: c.textPrimary),
                ),
                const SizedBox(height: GtSpace.s2),
                Flexible(
                  child: SingleChildScrollView(
                    child: DefaultTextStyle.merge(
                      textAlign: TextAlign.center,
                      style: GtTextStyles.bodyLg.copyWith(color: c.textSecondary),
                      child: body,
                    ),
                  ),
                ),
                const SizedBox(height: GtSpace.s6),
                if (sideBySide && secondary != null)
                  Row(
                    children: [
                      Expanded(child: secondary!),
                      const SizedBox(width: GtSpace.s3),
                      Expanded(child: primary),
                    ],
                  )
                else ...[
                  primary,
                  if (secondary != null) ...[const SizedBox(height: GtSpace.s3), secondary!],
                ],
                if (footer != null) ...[
                  const SizedBox(height: GtSpace.s3),
                  DefaultTextStyle.merge(
                    textAlign: TextAlign.center,
                    style: GtTextStyles.caption.copyWith(color: c.textSecondary),
                    child: footer!,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
