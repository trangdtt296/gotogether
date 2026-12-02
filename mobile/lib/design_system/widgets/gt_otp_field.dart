import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:gotogether/design_system/theme/gt_theme.dart';
import 'package:gotogether/design_system/tokens/gt_tokens.g.dart';
import 'package:gotogether/design_system/widgets/gt_icon.dart';
import 'package:material_ui/material_ui.dart';

/// Ô nhập mã OTP (design system · OtpField, APP-04): 6 ô 48×56, khe space-2, bo radius-xs, chữ
/// display-md. Một TextField ẩn phía sau nên dán cả mã / tự điền từ SMS-email đều được.
/// Sai mã: cả 6 ô viền danger-text + rung ngang 2 lần (bỏ khi giảm chuyển động).
class GtOtpField extends StatefulWidget {
  const GtOtpField({
    super.key,
    this.controller,
    this.length = 6,
    this.errorText,
    this.enabled = true,
    this.autofocus = true,
    this.onChanged,
    this.onCompleted,
  });

  final TextEditingController? controller;
  final int length;
  final String? errorText;
  final bool enabled;
  final bool autofocus;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onCompleted;

  @override
  State<GtOtpField> createState() => _GtOtpFieldState();
}

class _GtOtpFieldState extends State<GtOtpField> with SingleTickerProviderStateMixin {
  late final TextEditingController _controller = widget.controller ?? TextEditingController();
  final _focus = FocusNode();
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 400),
  );

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onText);
    _focus.addListener(() => setState(() {}));
  }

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
    _focus.dispose();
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
              Row(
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
              Positioned.fill(
                child: Opacity(
                  opacity: 0,
                  child: TextField(
                    controller: _controller,
                    focusNode: _focus,
                    enabled: widget.enabled,
                    autofocus: widget.autofocus,
                    keyboardType: TextInputType.number,
                    autofillHints: const [AutofillHints.oneTimeCode],
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(widget.length),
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
