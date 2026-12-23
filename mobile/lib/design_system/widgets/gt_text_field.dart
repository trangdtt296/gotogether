import 'package:flutter/services.dart';
import 'package:gotogether/design_system/theme/gt_theme.dart';
import 'package:gotogether/design_system/tokens/gt_tokens.g.dart';
import 'package:gotogether/design_system/widgets/gt_field_label.dart';
import 'package:gotogether/design_system/widgets/gt_icon.dart';
import 'package:material_ui/material_ui.dart';

/// Ô nhập mobile (design system · TextField): cao 56, bo radius-lg, nền surface-card, viền 1px
/// border-strong; nhãn luôn ở trên ô; focus viền 2px border-focus; lỗi viền 2px danger-text + icon
/// cảnh báo + chữ lỗi (lấy từ mã MSG). Chỉ đọc: nền surface-sunken + icon khóa.
/// Mật khẩu: nút icon con mắt 44×44 bên phải (trình đọc màn hình: "Hiện mật khẩu" / "Ẩn mật
/// khẩu"), tắt tự sửa chính tả và gợi ý. [clearable]: nút xóa nhanh khi ô có nội dung (cần
/// [controller]).
class GtTextField extends StatefulWidget {
  const GtTextField({
    super.key,
    required this.label,
    this.controller,
    this.placeholder,
    this.hint,
    this.errorText,
    this.isPassword = false,
    this.readOnly = false,
    this.enabled = true,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.inputFormatters,
    this.maxLength,
    this.focusNode,
    this.onChanged,
    this.onSubmitted,
    this.clearable = false,
    this.autocorrect = true,
    this.textCapitalization = TextCapitalization.none,
    this.showCounter = false,
    this.required = false,
    this.maxLines = 1,
    this.enforceMaxLength = true,
  });

  final String label;
  final TextEditingController? controller;

  /// Gợi ý trong ô – không dùng thay nhãn.
  final String? placeholder;

  /// Chữ hướng dẫn dưới ô (ẩn khi có lỗi).
  final String? hint;
  final String? errorText;
  final bool isPassword;
  final bool readOnly;
  final bool enabled;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final int? maxLength;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  /// Hiện nút xóa nhanh khi ô có nội dung; bấm thì xóa hết, giữ bàn phím.
  final bool clearable;

  /// Tự sửa chính tả và gợi ý từ (luôn tắt với ô mật khẩu).
  final bool autocorrect;

  /// Tự viết hoa (vd chữ cái đầu mỗi từ ở tên hiển thị APP-05).
  final TextCapitalization textCapitalization;

  /// Hiện bộ đếm "x/[maxLength]" ở góc phải dưới ô (cần [controller] và [maxLength]).
  final bool showCounter;

  /// Hiện dấu * đỏ sau nhãn (ô bắt buộc).
  final bool required;

  /// Lớn hơn 1: ô nhiều dòng, cao tối thiểu [maxLines] dòng.
  final int maxLines;

  /// `false`: vẫn nhập được quá [maxLength], màn hình tự báo lỗi (vd MSG-43-08).
  final bool enforceMaxLength;

  @override
  State<GtTextField> createState() => _GtTextFieldState();
}

class _GtTextFieldState extends State<GtTextField> {
  bool _obscured = true;

  @override
  void initState() {
    super.initState();
    widget.controller?.addListener(_onTextChanged);
  }

  @override
  void didUpdateWidget(GtTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_onTextChanged);
      widget.controller?.addListener(_onTextChanged);
    }
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_onTextChanged);
    super.dispose();
  }

  void _onTextChanged() {
    if (widget.clearable && mounted) setState(() {});
  }

  void _clear() {
    widget.controller?.clear();
    widget.onChanged?.call('');
  }

  OutlineInputBorder _border(Color color, double width) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(GtRadius.lg),
    borderSide: BorderSide(color: color, width: width),
  );

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final hasError = widget.errorText != null && widget.errorText!.isNotEmpty;
    final idle = widget.readOnly ? _border(c.borderHairline, 1) : _border(c.borderStrong, 1);
    final error = _border(c.dangerText, 2);

    Widget? suffix;
    if (widget.isPassword) {
      // Đang ẩn: icon mắt mở (bấm để hiện); đang hiện: icon mắt gạch (bấm để ẩn).
      suffix = Semantics(
        button: true,
        label: _obscured ? 'Hiện mật khẩu' : 'Ẩn mật khẩu',
        excludeSemantics: true,
        child: IconButton(
          onPressed: widget.enabled ? () => setState(() => _obscured = !_obscured) : null,
          constraints: const BoxConstraints(minWidth: GtSize.touchMin, minHeight: GtSize.touchMin),
          icon: AnimatedSwitcher(
            duration: GtDurations.micro,
            child: GtIcon(
              _obscured ? GtIconName.eye : GtIconName.eyeOff,
              key: ValueKey(_obscured),
              size: GtSize.iconSm,
              color: c.textSecondary,
            ),
          ),
        ),
      );
    } else if (widget.clearable &&
        widget.enabled &&
        !widget.readOnly &&
        (widget.controller?.text.isNotEmpty ?? false)) {
      suffix = IconButton(
        onPressed: _clear,
        tooltip: 'Xóa nội dung',
        constraints: const BoxConstraints(minWidth: GtSize.touchMin, minHeight: GtSize.touchMin),
        icon: GtIcon(GtIconName.close, size: GtSize.iconSm, color: c.textSecondary),
      );
    } else if (widget.readOnly) {
      suffix = Padding(
        padding: const EdgeInsets.only(right: GtSpace.s3),
        child: GtIcon(GtIconName.lock, size: GtSize.iconSm, color: c.textSecondary),
      );
    }

    return Opacity(
      opacity: widget.enabled ? 1 : GtOpacity.disabled,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          GtFieldLabel(widget.label, required: widget.required),
          const SizedBox(height: GtSpace.s2),
          TextField(
            controller: widget.controller,
            focusNode: widget.focusNode,
            enabled: widget.enabled,
            readOnly: widget.readOnly,
            obscureText: widget.isPassword && _obscured,
            autocorrect: widget.autocorrect && !widget.isPassword,
            enableSuggestions: widget.autocorrect && !widget.isPassword,
            keyboardType: widget.keyboardType,
            textCapitalization: widget.textCapitalization,
            textInputAction: widget.textInputAction,
            autofillHints: widget.autofillHints,
            inputFormatters: widget.inputFormatters,
            maxLength: widget.maxLength,
            maxLengthEnforcement: widget.enforceMaxLength ? null : MaxLengthEnforcement.none,
            minLines: widget.maxLines,
            maxLines: widget.maxLines,
            onChanged: widget.onChanged,
            onSubmitted: widget.onSubmitted,
            style: GtTextStyles.bodyMd.copyWith(
              color: widget.readOnly ? c.textSecondary : c.textPrimary,
            ),
            cursorColor: c.textPrimary,
            decoration: InputDecoration(
              hintText: widget.placeholder,
              hintStyle: GtTextStyles.bodyMd.copyWith(color: c.textSecondary),
              filled: true,
              fillColor: widget.readOnly ? c.surfaceSunken : c.surfaceCard,
              counterText: '',
              constraints: const BoxConstraints(minHeight: GtSize.fieldMobile),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: GtSpace.s4,
                vertical: GtSpace.s4,
              ),
              suffixIcon: suffix,
              suffixIconConstraints: const BoxConstraints(minWidth: GtSize.touchMin),
              enabledBorder: hasError ? error : idle,
              disabledBorder: idle,
              focusedBorder: hasError
                  ? error
                  : (widget.readOnly ? idle : _border(c.borderFocus, 2)),
            ),
          ),
          if (_showCounter)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _message(hasError, c) ?? const SizedBox.shrink()),
                Padding(
                  padding: const EdgeInsets.only(top: GtSpace.s2, left: GtSpace.s2),
                  child: Text(
                    '${widget.controller!.text.characters.length}/${widget.maxLength}',
                    style: GtTextStyles.bodySm.copyWith(color: c.textSecondary),
                  ),
                ),
              ],
            )
          else
            ?_message(hasError, c),
        ],
      ),
    );
  }
}

extension on _GtTextFieldState {
  bool get _showCounter =>
      widget.showCounter && widget.controller != null && widget.maxLength != null;

  Widget? _message(bool hasError, GtColors c) {
    if (hasError) {
      return _FieldMessage(text: widget.errorText!, color: c.dangerText, isError: true);
    }
    final hint = widget.hint;
    return hint == null ? null : _FieldMessage(text: hint, color: c.textSecondary);
  }
}

class _FieldMessage extends StatelessWidget {
  const _FieldMessage({required this.text, required this.color, this.isError = false});

  final String text;
  final Color color;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: isError,
      child: Padding(
        padding: const EdgeInsets.only(top: GtSpace.s2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isError) ...[
              GtIcon(GtIconName.warning, size: GtSize.iconSm, color: color),
              const SizedBox(width: GtSpace.s1),
            ],
            Expanded(
              child: Text(
                text,
                style: GtTextStyles.bodySm.copyWith(
                  color: color,
                  fontWeight: isError ? FontWeight.w600 : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
