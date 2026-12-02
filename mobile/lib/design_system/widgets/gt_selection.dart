import 'package:gotogether/design_system/theme/gt_theme.dart';
import 'package:gotogether/design_system/tokens/gt_tokens.g.dart';
import 'package:gotogether/design_system/widgets/gt_icon.dart';
import 'package:material_ui/material_ui.dart';

/// Checkbox 24×24 (design system · SelectionControls): viền 2px border-strong, bo radius-xs;
/// chọn: nền brand-ink + dấu tick brand-cream. Vùng chạm thật ≥ 44 gồm cả nhãn.
/// Ô đồng ý điều khoản ở APP-49 không bao giờ chọn sẵn (QĐ-45) – truyền `value: false` lúc đầu.
class GtCheckbox extends StatelessWidget {
  const GtCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.errorText,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final Widget? label;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final hasError = errorText != null;
    final box = AnimatedContainer(
      duration: GtDurations.micro,
      curve: GtEasing.standard,
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: value ? c.textPrimary : c.surfaceCard,
        borderRadius: BorderRadius.circular(GtRadius.xs),
        border: Border.all(
          color: hasError ? c.dangerText : (value ? c.textPrimary : c.borderStrong),
          width: 2,
        ),
      ),
      child: value ? GtIcon(GtIconName.check, size: 18, color: c.surfacePage) : null,
    );
    return _SelectableRow(
      control: box,
      label: label,
      errorText: errorText,
      enabled: onChanged != null,
      semantics: (child) => Semantics(checked: value, child: child),
      onTap: onChanged == null ? null : () => onChanged!(!value),
    );
  }
}

/// Radio 24×24 tròn, chọn: chấm brand-ink ở giữa.
class GtRadio<T> extends StatelessWidget {
  const GtRadio({
    super.key,
    required this.value,
    required this.groupValue,
    required this.onChanged,
    this.label,
  });

  final T value;
  final T? groupValue;
  final ValueChanged<T>? onChanged;
  final Widget? label;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final selected = value == groupValue;
    final dot = AnimatedContainer(
      duration: GtDurations.micro,
      width: 24,
      height: 24,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: c.surfaceCard,
        border: Border.all(color: selected ? c.textPrimary : c.borderStrong, width: 2),
      ),
      child: AnimatedScale(
        scale: selected ? 1 : 0,
        duration: GtDurations.micro,
        child: Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(shape: BoxShape.circle, color: c.textPrimary),
        ),
      ),
    );
    return _SelectableRow(
      control: dot,
      label: label,
      enabled: onChanged != null,
      semantics: (child) =>
          Semantics(checked: selected, inMutuallyExclusiveGroup: true, child: child),
      onTap: onChanged == null ? null : () => onChanged!(value),
    );
  }
}

/// Switch 52×32: tắt nền border-strong, bật nền success. Chỉ dùng cho thiết lập có hiệu lực ngay
/// (4 công tắc thông báo APP-42); cần nút Lưu thì dùng checkbox.
class GtSwitch extends StatelessWidget {
  const GtSwitch({super.key, required this.value, required this.onChanged, this.label});

  final bool value;
  final ValueChanged<bool>? onChanged;
  final Widget? label;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final track = AnimatedContainer(
      duration: GtDurations.micro,
      curve: GtEasing.standard,
      width: 52,
      height: 32,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: value ? c.success : c.borderStrong,
        borderRadius: BorderRadius.circular(GtRadius.pill),
      ),
      child: AnimatedAlign(
        duration: GtDurations.micro,
        curve: GtEasing.standard,
        alignment: value ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          width: 26,
          height: 26,
          decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
          child: value ? GtIcon(GtIconName.check, size: 16, color: c.successText) : null,
        ),
      ),
    );
    return _SelectableRow(
      control: track,
      label: label,
      controlFirst: false,
      enabled: onChanged != null,
      semantics: (child) => Semantics(toggled: value, child: child),
      onTap: onChanged == null ? null : () => onChanged!(!value),
    );
  }
}

/// Hàng chung: control + nhãn bấm được, vùng chạm ≥ 44, disabled = opacity-disabled.
class _SelectableRow extends StatelessWidget {
  const _SelectableRow({
    required this.control,
    required this.enabled,
    required this.semantics,
    required this.onTap,
    this.label,
    this.errorText,
    this.controlFirst = true,
  });

  final Widget control;
  final Widget? label;
  final String? errorText;
  final bool enabled;
  final bool controlFirst;
  final Widget Function(Widget child) semantics;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final text = label == null
        ? null
        : Expanded(
            child: DefaultTextStyle.merge(
              style: GtTextStyles.bodyMd.copyWith(color: c.textPrimary),
              child: label!,
            ),
          );
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: GtSize.touchMin, minWidth: GtSize.touchMin),
      child: Row(
        mainAxisSize: label == null ? MainAxisSize.min : MainAxisSize.max,
        children: [
          if (!controlFirst && text != null) ...[text, const SizedBox(width: GtSpace.s3)],
          control,
          if (controlFirst && text != null) ...[const SizedBox(width: GtSpace.s3), text],
        ],
      ),
    );
    return Opacity(
      opacity: enabled ? 1 : GtOpacity.disabled,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          MergeSemantics(
            child: semantics(
              Semantics(
                enabled: enabled,
                child: InkWell(
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(GtRadius.xs),
                  child: row,
                ),
              ),
            ),
          ),
          if (errorText != null)
            Padding(
              padding: const EdgeInsets.only(left: 36),
              child: Text(errorText!, style: GtTextStyles.bodySm.copyWith(color: c.dangerText)),
            ),
        ],
      ),
    );
  }
}
