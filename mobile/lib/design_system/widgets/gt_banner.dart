import 'package:gotogether/design_system/theme/gt_theme.dart';
import 'package:gotogether/design_system/tokens/gt_tokens.g.dart';
import 'package:gotogether/design_system/widgets/gt_badge.dart';
import 'package:gotogether/design_system/widgets/gt_icon.dart';
import 'package:material_ui/material_ui.dart';

/// Icon mặc định theo tông.
GtIconName gtToneIcon(GtTone tone) => switch (tone) {
  GtTone.success => GtIconName.check,
  GtTone.warning || GtTone.danger => GtIconName.warning,
  GtTone.premium => GtIconName.star,
  GtTone.info || GtTone.neutral => GtIconName.bell,
};

/// Banner / thông báo inline (design system · Toast): nền *-tint, viền trái 4px *-text, icon 20
/// *-text, chữ body-sm. Bắt buộc có icon VÀ chữ; chữ lấy nguyên văn từ bảng MSG.
/// Lỗi mạng / máy chủ = banner đầu màn hình, không khóa app (APP-47).
class GtBanner extends StatelessWidget {
  const GtBanner({
    super.key,
    required this.message,
    this.tone = GtTone.info,
    this.title,
    this.icon,
    this.actionLabel,
    this.onAction,
    this.onDismiss,
    this.footer,
  });

  final String message;
  final GtTone tone;
  final String? title;
  final GtIconName? icon;

  /// Lỗi cần hành động phải có nút ("Thử lại", "Cập nhật").
  final String? actionLabel;
  final VoidCallback? onAction;
  final VoidCallback? onDismiss;

  /// Dòng phụ dưới nội dung (vd "Vẫn chưa kết nối được").
  final String? footer;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final t = gtToneColors(c, tone);
    final urgent = tone == GtTone.warning || tone == GtTone.danger;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        decoration: BoxDecoration(
          color: t.tint,
          borderRadius: BorderRadius.circular(GtRadius.xs),
          border: Border(left: BorderSide(color: t.text, width: 4)),
        ),
        padding: const EdgeInsets.fromLTRB(GtSpace.s3, GtSpace.s3, GtSpace.s2, GtSpace.s3),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: GtIcon(icon ?? gtToneIcon(tone), size: GtSize.iconSm, color: t.text),
            ),
            const SizedBox(width: GtSpace.s2),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (title != null && title!.isNotEmpty)
                    Text(
                      title!,
                      style: GtTextStyles.bodySm.copyWith(
                        fontWeight: FontWeight.w700,
                        color: c.textPrimary,
                      ),
                    ),
                  Text(message, style: GtTextStyles.bodySm.copyWith(color: c.textPrimary)),
                  if (footer != null)
                    Padding(
                      padding: const EdgeInsets.only(top: GtSpace.s1),
                      child: Text(footer!, style: GtTextStyles.caption.copyWith(color: t.text)),
                    ),
                ],
              ),
            ),
            if (actionLabel != null && onAction != null)
              TextButton(
                onPressed: onAction,
                style: TextButton.styleFrom(
                  foregroundColor: urgent ? t.text : c.actionText,
                  minimumSize: const Size(GtSize.touchMin, GtSize.touchMin),
                  padding: const EdgeInsets.symmetric(horizontal: GtSpace.s2),
                  textStyle: GtTextStyles.bodySm.copyWith(fontWeight: FontWeight.w700),
                ),
                child: Text(actionLabel!),
              ),
            if (onDismiss != null)
              IconButton(
                onPressed: onDismiss,
                tooltip: 'Đóng thông báo',
                constraints: const BoxConstraints(
                  minWidth: GtSize.touchMin,
                  minHeight: GtSize.touchMin,
                ),
                icon: GtIcon(GtIconName.close, size: GtSize.iconSm, color: c.textSecondary),
              ),
          ],
        ),
      ),
    );
  }
}

/// Snackbar: nổi trên vùng hành động, tự tắt sau 4 giây, tối đa 1 hành động, tối đa 2 dòng.
/// Dùng cho xác nhận ngắn: đã sao chép, đã lưu ảnh, hoàn tác.
void showGtSnackbar(
  BuildContext context, {
  required String message,
  GtTone tone = GtTone.success,
  String? actionLabel,
  VoidCallback? onAction,
  Duration duration = const Duration(seconds: 4),
}) {
  final c = context.gt;
  final t = gtToneColors(c, tone);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        duration: duration,
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.surfaceInverse,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(GtRadius.sm)),
        content: Row(
          children: [
            GtIcon(gtToneIcon(tone), size: GtSize.iconSm, color: t.solid),
            const SizedBox(width: GtSpace.s2),
            Expanded(
              child: Text(
                message,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GtTextStyles.bodySm.copyWith(color: c.textOnInverse),
              ),
            ),
          ],
        ),
        action: actionLabel == null
            ? null
            : SnackBarAction(
                label: actionLabel,
                textColor: c.brandMustard,
                onPressed: onAction ?? () {},
              ),
      ),
    );
}
