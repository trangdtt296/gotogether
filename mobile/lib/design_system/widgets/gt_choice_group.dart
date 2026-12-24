import 'package:gotogether/design_system/theme/gt_theme.dart';
import 'package:gotogether/design_system/tokens/gt_tokens.g.dart';
import 'package:gotogether/design_system/widgets/gt_field_label.dart';
import 'package:gotogether/design_system/widgets/gt_inline_error.dart';
import 'package:material_ui/material_ui.dart';

/// Một lựa chọn trong [GtChoiceGroup].
class GtChoice<T> {
  const GtChoice({required this.value, required this.label});

  final T value;
  final String label;
}

/// Nhóm nút chọn 1 (giới tính, thành phố chính ở APP-05 / APP-41): các nút cao 48 chia đều một hàng,
/// bo radius-md; đang chọn nền brand-ink chữ trắng; có lỗi thì viền danger-text và dòng báo lỗi bên
/// dưới. Trình đọc màn hình đọc như nút radio trong nhóm có nhãn [label].
class GtChoiceGroup<T> extends StatelessWidget {
  const GtChoiceGroup({
    super.key,
    required this.label,
    required this.choices,
    required this.value,
    required this.onChanged,
    this.required = false,
    this.errorText,
  });

  final String label;
  final List<GtChoice<T>> choices;
  final T? value;

  /// `null` = vô hiệu (vd đang gửi).
  final ValueChanged<T>? onChanged;

  /// Hiện dấu * đỏ sau nhãn.
  final bool required;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final hasError = errorText != null && errorText!.isNotEmpty;
    return Opacity(
      opacity: onChanged == null ? GtOpacity.disabled : 1,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          GtFieldLabel(label, required: required),
          const SizedBox(height: GtSpace.s2),
          Semantics(
            container: true,
            label: label,
            child: Row(
              children: [
                for (var i = 0; i < choices.length; i++) ...[
                  if (i > 0) const SizedBox(width: GtSpace.s2),
                  Expanded(
                    child: _ChoiceButton(
                      label: choices[i].label,
                      selected: choices[i].value == value,
                      hasError: hasError,
                      onTap: onChanged == null ? null : () => onChanged!(choices[i].value),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (hasError) ...[const SizedBox(height: GtSpace.s2), GtInlineError(message: errorText!)],
        ],
      ),
    );
  }
}

class _ChoiceButton extends StatelessWidget {
  const _ChoiceButton({
    required this.label,
    required this.selected,
    required this.hasError,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool hasError;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final border = selected
        ? BorderSide.none
        : BorderSide(color: hasError ? c.dangerText : c.borderStrong, width: hasError ? 2 : 1);
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      excludeSemantics: true,
      label: label,
      child: Material(
        color: selected ? c.surfaceInverse : c.surfaceCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(GtRadius.md),
          side: border,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: AnimatedContainer(
            duration: context.gtReduceMotion ? Duration.zero : GtDurations.micro,
            constraints: const BoxConstraints(minHeight: GtSize.controlMd),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: GtSpace.s1, vertical: GtSpace.s2),
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: GtTextStyles.labelMd.copyWith(
                color: selected ? c.textOnInverse : c.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
