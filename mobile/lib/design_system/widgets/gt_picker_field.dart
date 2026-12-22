import 'package:gotogether/design_system/theme/gt_theme.dart';
import 'package:gotogether/design_system/tokens/gt_tokens.g.dart';
import 'package:gotogether/design_system/widgets/gt_field_label.dart';
import 'package:gotogether/design_system/widgets/gt_icon.dart';
import 'package:gotogether/design_system/widgets/gt_inline_error.dart';
import 'package:material_ui/material_ui.dart';

/// Ô chọn giá trị (design system · TextField dạng chọn): trông như ô nhập cao 56 nhưng không gõ tay,
/// bấm vào để mở bảng chọn (vd ngày sinh APP-05). Có [value] thì hiện giá trị, không thì hiện
/// [placeholder] mờ; [icon] bên phải. [active]: bảng chọn đang mở (viền 2px border-focus). Có lỗi
/// thì viền 2px danger-text và dòng báo lỗi thay cho [hint].
class GtPickerField extends StatelessWidget {
  const GtPickerField({
    super.key,
    required this.label,
    required this.onTap,
    this.value,
    this.placeholder,
    this.hint,
    this.errorText,
    this.icon,
    this.required = false,
    this.active = false,
  });

  final String label;
  final String? value;
  final String? placeholder;

  /// Chữ dưới ô (ẩn khi có lỗi).
  final String? hint;
  final String? errorText;
  final GtIconName? icon;
  final bool required;
  final bool active;

  /// `null` = vô hiệu.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final hasError = errorText != null && errorText!.isNotEmpty;
    final side = hasError
        ? BorderSide(color: c.dangerText, width: 2)
        : active
        ? BorderSide(color: c.borderFocus, width: 2)
        : BorderSide(color: c.borderStrong);
    final hasValue = value != null && value!.isNotEmpty;
    return Opacity(
      opacity: onTap == null ? GtOpacity.disabled : 1,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          GtFieldLabel(label, required: required),
          const SizedBox(height: GtSpace.s2),
          Semantics(
            button: true,
            label: label,
            value: hasValue ? value : placeholder,
            excludeSemantics: true,
            child: Material(
              color: c.surfaceCard,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(GtRadius.lg),
                side: side,
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: GtSize.fieldMobile),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: GtSpace.s4),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            hasValue ? value! : (placeholder ?? ''),
                            style: GtTextStyles.bodyMd.copyWith(
                              color: hasValue ? c.textPrimary : c.textSecondary,
                            ),
                          ),
                        ),
                        if (icon != null)
                          GtIcon(icon!, size: GtSize.iconSm, color: c.textSecondary),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (hasError) ...[
            const SizedBox(height: GtSpace.s2),
            GtInlineError(message: errorText!),
          ] else if (hint != null)
            Padding(
              padding: const EdgeInsets.only(top: GtSpace.s2),
              child: Text(hint!, style: GtTextStyles.bodySm.copyWith(color: c.textSecondary)),
            ),
        ],
      ),
    );
  }
}
