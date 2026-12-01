import 'package:gotogether/design_system/tokens/gt_colors.dart';
import 'package:gotogether/design_system/tokens/gt_radius.dart';
import 'package:gotogether/design_system/tokens/gt_typography.dart';
import 'package:material_ui/material_ui.dart';

enum GtButtonVariant { primary, secondary }

/// Nút chuẩn: cao 56, bo 18. primary = nền đỏ chữ trắng (btn-p); secondary = viền ink (btn-s).
class GtButton extends StatelessWidget {
  const GtButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = GtButtonVariant.primary,
    this.loading = false,
  });

  const GtButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
  }) : variant = GtButtonVariant.secondary;

  final String label;
  final VoidCallback? onPressed;
  final GtButtonVariant variant;
  final bool loading;

  bool get _isPrimary => variant == GtButtonVariant.primary;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(GtRadius.button),
      side: _isPrimary ? BorderSide.none : const BorderSide(color: GtColors.ink, width: 2),
    );
    return SizedBox(
      height: 56,
      width: double.infinity,
      child: TextButton(
        onPressed: enabled ? onPressed : null,
        style: TextButton.styleFrom(
          backgroundColor: _isPrimary ? GtColors.red : Colors.transparent,
          foregroundColor: _isPrimary ? Colors.white : GtColors.ink,
          disabledBackgroundColor: _isPrimary ? GtColors.red.withValues(alpha: 0.45) : null,
          disabledForegroundColor: _isPrimary ? Colors.white : GtColors.sub,
          shape: shape,
          textStyle: GtTypography.buttonText,
        ),
        child: loading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
              )
            : Text(label),
      ),
    );
  }
}
