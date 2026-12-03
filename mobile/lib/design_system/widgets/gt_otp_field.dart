import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:gotogether/design_system/theme/gt_theme.dart';
import 'package:gotogether/design_system/tokens/gt_tokens.g.dart';
import 'package:gotogether/design_system/widgets/gt_icon.dart';
import 'package:material_ui/material_ui.dart';

/// Ô nhập mã OTP (design system · OtpField, APP-04): 6 ô 48×56, khe space-2, bo radius-xs, chữ
/// display-md. Một TextField ẩn phía sau nên dán cả mã / tự điền từ SMS-email đều được.
/// Sai mã: cả 6 ô viền danger-text + rung ngang 2 lần (bỏ khi giảm chuyển động).
/// Dán chuỗi mã ở bất kỳ ô nào: bỏ ký tự không phải số, lấy [length] chữ số đầu (A3, BR-09 của
/// APP-04). [enabled] = false thì các ô mờ đi (đang kiểm tra mã).
class GtOtpField extends StatefulWidget {
  const GtOtpField({
    super.key,
    this.controller,
    this.focusNode,
    this.length = 6,
    this.errorText,
    this.enabled = true,
    this.restartOnInput = false,
    this.autofocus = true,
    this.onChanged,
    this.onCompleted,
  });

  final TextEditingController? controller;

  /// Để màn hình đưa con trỏ về ô đầu sau khi xóa mã (E1 của APP-04).
  final FocusNode? focusNode;
  final int length;
  final String? errorText;
  final bool enabled;

  /// `true` (thường sau khi báo mã sai): gõ hoặc xóa tiếp thì xóa cả mã cũ, nhập lại từ ô đầu (E1
  /// của APP-04).
  final bool restartOnInput;
  final bool autofocus;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onCompleted;

  @override
  State<GtOtpField> createState() => _GtOtpFieldState();
}

class _GtOtpFieldState extends State<GtOtpField> with SingleTickerProviderStateMixin {
  late final TextEditingController _controller = widget.controller ?? TextEditingController();
  late final FocusNode _focus = widget.focusNode ?? FocusNode();
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 400),
  );

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onText);
    _focus.addListener(_onFocus);
  }

  void _onFocus() => setState(() {});

  @override
  void didUpdateWidget(GtOtpField old) {
    super.didUpdateWidget(old);
    final newError = widget.errorText != null && widget.errorText != old.errorText;
    if (newError && !context.gtReduceMotion) _shake.forward(from: 0);
  }

  void _onText() => setState(() {});

  @override
  void dispose() {
    _controller.removeListener(_onText);
    if (widget.controller == null) _controller.dispose();
    _focus.removeListener(_onFocus);
    if (widget.focusNode == null) _focus.dispose();
    _shake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final code = _controller.text;
    final hasError = widget.errorText != null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: _shake,
          // Rung ngang 2 lần: sin 2 chu kỳ, biên độ giảm dần
          builder: (context, child) => Transform.translate(
            offset: Offset(math.sin(_shake.value * 4 * math.pi) * 8 * (1 - _shake.value), 0),
            child: child,
          ),
          child: Stack(
            children: [
              AnimatedOpacity(
                duration: GtDurations.micro,
                opacity: widget.enabled ? 1 : 0.5,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < widget.length; i++) ...[
                      if (i > 0) const SizedBox(width: GtSpace.s2),
                      _Cell(
                        digit: i < code.length ? code[i] : '',
                        active: _focus.hasFocus && i == math.min(code.length, widget.length - 1),
                        hasError: hasError,
                      ),
                    ],
                  ],
                ),
              ),
              Positioned.fill(
                child: Opacity(
                  opacity: 0,
                  child: Semantics(
                    // NFR mục 12 của APP-04: "Mã xác nhận, ô 1 trên 6…"
                    label:
                        'Mã xác nhận, ô ${math.min(code.length + 1, widget.length)} trên '
                        '${widget.length}',
                    child: TextField(
                      controller: _controller,
                      focusNode: _focus,
                      enabled: widget.enabled,
                      autofocus: widget.autofocus,
                      keyboardType: TextInputType.number,
                      autofillHints: const [AutofillHints.oneTimeCode],
                      inputFormatters: [
                        _OtpInputFormatter(widget.length, () => widget.restartOnInput),
                      ],
                      showCursor: false,
                      enableInteractiveSelection: false,
                      decoration: const InputDecoration(border: InputBorder.none, counterText: ''),
                      onChanged: (v) {
                        widget.onChanged?.call(v);
                        if (v.length == widget.length) widget.onCompleted?.call(v);
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (hasError)
          Semantics(
            liveRegion: true,
            child: Padding(
              padding: const EdgeInsets.only(top: GtSpace.s3),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GtIcon(GtIconName.warning, size: GtSize.iconSm, color: c.dangerText),
                  const SizedBox(width: GtSpace.s1),
                  Flexible(
                    child: Text(
                      widget.errorText!,
                      textAlign: TextAlign.center,
                      style: GtTextStyles.bodySm.copyWith(color: c.dangerText),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({required this.digit, required this.active, required this.hasError});

  final String digit;
  final bool active;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final (color, width) = hasError
        ? (c.dangerText, 2.0)
        : (active ? (c.borderFocus, 2.0) : (c.borderStrong, 1.0));
    return AnimatedContainer(
      duration: GtDurations.micro,
      width: 48,
      height: 56,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: c.surfaceCard,
        borderRadius: BorderRadius.circular(GtRadius.xs),
        border: Border.all(color: color, width: width),
      ),
      child: Text(digit, style: GtTextStyles.displayMd.copyWith(color: c.textPrimary)),
    );
  }
}

/// Chỉ nhận số, tối đa [length] chữ số. Dán (thêm nhiều ký tự một lúc) thì thay cả mã bằng các chữ
/// số của chuỗi vừa dán, như dán vào ô đầu (A3 của APP-04).
class _OtpInputFormatter extends TextInputFormatter {
  _OtpInputFormatter(this.length, this.restart);

  final int length;

  /// Đang ở chế độ nhập lại: chỉ giữ phần vừa gõ / dán, xóa thì xóa hết.
  final bool Function() restart;

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var text = newValue.text;
    final inserted = newValue.text.length - oldValue.text.length;
    final appended = oldValue.text.isNotEmpty && newValue.text.startsWith(oldValue.text);
    if (restart() && oldValue.text.isNotEmpty) {
      text = appended ? newValue.text.substring(oldValue.text.length) : '';
    } else if (inserted > 1 && appended) {
      text = newValue.text.substring(oldValue.text.length);
    }
    var digits = text.replaceAll(RegExp('[^0-9]'), '');
    if (digits.length > length) digits = digits.substring(0, length);
    return TextEditingValue(
      text: digits,
      selection: TextSelection.collapsed(offset: digits.length),
    );
  }
}
