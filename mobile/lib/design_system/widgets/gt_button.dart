import 'package:gotogether/design_system/theme/gt_theme.dart';
import 'package:gotogether/design_system/tokens/gt_tokens.g.dart';
import 'package:gotogether/design_system/widgets/gt_focus_ring.dart';
import 'package:gotogether/design_system/widgets/gt_icon.dart';
import 'package:material_ui/material_ui.dart';

enum GtButtonVariant {
  /// Nền action-strong, chữ text-on-brand – hành động chính duy nhất của màn hình.
  primary,

  /// Trong suốt + viền 2px brand-ink – hành động phụ ngang hàng.
  secondary,

  /// Trong suốt, chữ action-text, cao 44 – bỏ qua, liên kết hành động.
  ghost,

  /// Nền danger – xóa tài khoản, giải tán nhóm; luôn đi qua dialog xác nhận.
  destructive,
}

/// Nút chuẩn mobile (design system · Button): cao 56 (ghost 44), bo radius-lg (ghost radius-xs),
/// nhãn label-lg. Trạng thái: pressed (nền đậm hơn + scale 0.98) · focus (vòng border-focus)
/// · disabled (opacity-disabled) · loading (spinner thay nhãn, giữ bề rộng, chặn bấm lặp).
class GtButton extends StatefulWidget {
  const GtButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = GtButtonVariant.primary,
    this.isLoading = false,
    this.icon,
    this.expand = true,
    this.compact = false,
  });

  const GtButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
    this.expand = true,
    this.compact = false,
  }) : variant = GtButtonVariant.secondary;

  const GtButton.ghost({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
    this.expand = false,
    this.compact = false,
  }) : variant = GtButtonVariant.ghost;

  const GtButton.destructive({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
    this.expand = true,
    this.compact = false,
  }) : variant = GtButtonVariant.destructive;

  final String label;
  final VoidCallback? onPressed;
  final GtButtonVariant variant;
  final bool isLoading;
  final GtIconName? icon;

  /// Chiếm đủ bề rộng (mặc định với nút ở vùng hành động dưới đáy).
  final bool expand;

  /// Hai nút đặt cạnh nhau: cao 48, nhãn label-md, lề hẹp để chữ không bị cắt.
  final bool compact;

  @override
  State<GtButton> createState() => _GtButtonState();
}

class _GtButtonState extends State<GtButton> {
  bool _pressed = false;
  bool _focused = false;

  bool get _enabled => widget.onPressed != null && !widget.isLoading;

  void _setPressed(bool value) {
    if (_enabled && _pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final v = widget.variant;
    final ghost = v == GtButtonVariant.ghost;
    final (Color bg, Color bgPressed, Color fg) = switch (v) {
      // Nền action-strong: chữ đạt tương phản WCAG AA (4,5:1) ở mọi bộ giao diện
      GtButtonVariant.primary => (
        c.actionStrong,
        Color.alphaBlend(c.brandInk.withValues(alpha: 0.12), c.actionStrong),
        c.textOnBrand,
      ),
      GtButtonVariant.destructive => (c.danger, c.dangerText, c.textOnBrand),
      GtButtonVariant.secondary => (Colors.transparent, c.surfaceSunken, c.textPrimary),
      GtButtonVariant.ghost => (Colors.transparent, c.actionTint, c.actionText),
    };
    final radius = BorderRadius.circular(ghost ? GtRadius.xs : GtRadius.lg);
    final reduceMotion = context.gtReduceMotion;

    final content = widget.isLoading
        ? SizedBox.square(
            dimension: ghost ? 20 : 22,
            child: CircularProgressIndicator(strokeWidth: 2.5, color: fg),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.icon != null) ...[
                GtIcon(widget.icon!, color: fg),
                const SizedBox(width: GtSpace.s2),
              ],
              Flexible(
                child: Text(
                  widget.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: (ghost || widget.compact ? GtTextStyles.labelMd : GtTextStyles.labelLg)
                      .copyWith(color: fg),
                ),
              ),
            ],
          );

    final button = AnimatedScale(
      scale: _pressed && !reduceMotion ? 0.98 : 1,
      duration: GtDurations.instant,
      curve: GtEasing.standard,
      child: AnimatedContainer(
        duration: GtDurations.instant,
        curve: GtEasing.standard,
        constraints: BoxConstraints(
          minHeight: ghost
              ? GtSize.controlSm
              : widget.compact
              ? GtSize.touchMin
              : GtSize.controlLg,
          minWidth: widget.expand ? double.infinity : GtSize.touchMin,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: ghost || widget.compact ? GtSpace.s3 : GtSpace.s6,
        ),
        decoration: BoxDecoration(
          color: _pressed ? bgPressed : bg,
          borderRadius: radius,
          // Viền brand-ink ở theme sáng; theme tối dùng text-primary để còn nhìn thấy
          border: v == GtButtonVariant.secondary
              ? Border.all(color: c.textPrimary, width: 2)
              : null,
        ),
        // Không dùng alignment (Container sẽ giãn hết chiều cao cha); Row tự canh giữa
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [Flexible(child: content)],
        ),
      ),
    );

    return Semantics(
      button: true,
      enabled: _enabled,
      label: widget.isLoading ? widget.label : null,
      child: Opacity(
        opacity: widget.onPressed == null ? GtOpacity.disabled : 1,
        child: GtFocusRing(
          focused: _focused,
          borderRadius: radius,
          child: FocusableActionDetector(
            enabled: _enabled,
            onShowFocusHighlight: (f) => setState(() => _focused = f),
            actions: {
              ActivateIntent: CallbackAction<ActivateIntent>(
                onInvoke: (_) => widget.onPressed?.call(),
              ),
            },
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (_) => _setPressed(true),
              onTapUp: (_) => _setPressed(false),
              onTapCancel: () => _setPressed(false),
              onTap: _enabled ? widget.onPressed : null,
              child: button,
            ),
          ),
        ),
      ),
    );
  }
}
