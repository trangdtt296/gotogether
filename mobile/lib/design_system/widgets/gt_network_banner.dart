import 'package:gotogether/design_system/theme/gt_theme.dart';
import 'package:gotogether/design_system/tokens/gt_tokens.g.dart';
import 'package:gotogether/design_system/widgets/gt_badge.dart';
import 'package:gotogether/design_system/widgets/gt_banner.dart';
import 'package:material_ui/material_ui.dart';

/// Banner lỗi mạng / máy chủ nổi ở đầu màn hình, không khóa app (APP-47 BR-02, QĐ-22).
/// Dựng trên GtBanner tông danger, thêm safe area + nền thẻ + bóng nhẹ để nổi trên nội dung.
class GtNetworkBanner extends StatelessWidget {
  const GtNetworkBanner({
    super.key,
    required this.message,
    this.title,
    this.retryErrorText,
    this.icon = GtIconName.warning,
    this.retryLabel = 'Thử lại',
    this.onRetry,
    this.onDismiss,
  });

  final String? title;
  final String message;
  final String? retryErrorText;
  final GtIconName icon;
  final String retryLabel;
  final VoidCallback? onRetry;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(GtSpace.s3, GtSpace.s1, GtSpace.s3, 0),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: context.gt.surfaceCard,
              borderRadius: BorderRadius.circular(GtRadius.xs),
              boxShadow: context.gtShadows.raised,
            ),
            child: GtBanner(
              tone: GtTone.danger,
              icon: icon,
              title: title,
              message: message,
              footer: retryErrorText,
              actionLabel: onRetry == null ? null : retryLabel,
              onAction: onRetry,
              onDismiss: onDismiss,
            ),
          ),
        ),
      ),
    );
  }
}
