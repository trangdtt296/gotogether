import 'package:gotogether/design_system/theme/gt_theme.dart';
import 'package:gotogether/design_system/tokens/gt_tokens.g.dart';
import 'package:gotogether/design_system/widgets/gt_logo.dart';
import 'package:material_ui/material_ui.dart';

/// Trạng thái trống (design system · EmptyState): minh họa 120px (tạm dùng con tem mono mờ
/// opacity-pattern), tiêu đề display-sm, mô tả body-md text-secondary rộng tối đa ~28ch,
/// 1 nút chính + tối đa 1 nút phụ. Mô tả phải nói "vì sao trống" VÀ "làm gì tiếp".
/// Lỗi tải KHÔNG dùng EmptyState – dùng GtBanner tông danger + Thử lại.
class GtEmptyState extends StatelessWidget {
  const GtEmptyState({
    super.key,
    required this.title,
    required this.description,
    this.primaryAction,
    this.secondaryAction,
    this.illustration,
  });

  final String title;
  final String description;
  final Widget? primaryAction;
  final Widget? secondaryAction;

  /// Minh họa riêng (bộ illustration sẽ thay sau); null = con tem mono mờ.
  final Widget? illustration;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: GtSpace.s6, vertical: GtSpace.s16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child:
                illustration ??
                const Opacity(
                  opacity: GtOpacity.pattern * 3,
                  child: GtLogo(size: 120, showWordmark: false, tone: GtLogoTone.mono),
                ),
          ),
          const SizedBox(height: GtSpace.s6),
          Text(
            title,
            textAlign: TextAlign.center,
            style: GtTextStyles.displaySm.copyWith(color: c.textPrimary),
          ),
          const SizedBox(height: GtSpace.s2),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 300),
            child: Text(
              description,
              textAlign: TextAlign.center,
              style: GtTextStyles.bodyMd.copyWith(color: c.textSecondary),
            ),
          ),
          if (primaryAction != null) ...[const SizedBox(height: GtSpace.s6), primaryAction!],
          if (secondaryAction != null) ...[const SizedBox(height: GtSpace.s3), secondaryAction!],
        ],
      ),
    );
  }
}
