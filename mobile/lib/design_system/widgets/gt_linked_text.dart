import 'package:flutter/gestures.dart';
import 'package:gotogether/design_system/theme/gt_theme.dart';
import 'package:gotogether/design_system/tokens/gt_tokens.g.dart';
import 'package:material_ui/material_ui.dart';

/// Một đoạn của [GtLinkedText]; [onTap] khác `null` là cụm gạch chân bấm được.
class GtTextPart {
  const GtTextPart(this.text) : onTap = null;
  const GtTextPart.link(this.text, this.onTap);

  final String text;
  final VoidCallback? onTap;
}

/// Đoạn chữ có cụm gạch chân bấm được (vd "Tôi đồng ý với **Điều khoản sử dụng**"), tự quản lý
/// vòng đời của các bộ nhận chạm. Bấm cụm gạch chân không làm bấm vào widget cha (vd ô tích).
class GtLinkedText extends StatefulWidget {
  const GtLinkedText({super.key, required this.parts, this.style});

  final List<GtTextPart> parts;

  /// Mặc định body-sm, màu chữ chính.
  final TextStyle? style;

  @override
  State<GtLinkedText> createState() => _GtLinkedTextState();
}

class _GtLinkedTextState extends State<GtLinkedText> {
  final _recognizers = <TapGestureRecognizer>[];

  @override
  void dispose() {
    _disposeRecognizers();
    super.dispose();
  }

  void _disposeRecognizers() {
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();
  }

  @override
  Widget build(BuildContext context) {
    final style = widget.style ?? GtTextStyles.bodySm.copyWith(color: context.gt.textPrimary);
    final link = style.copyWith(fontWeight: FontWeight.w800, decoration: TextDecoration.underline);
    _disposeRecognizers();
    final spans = <TextSpan>[
      for (final p in widget.parts)
        if (p.onTap == null)
          TextSpan(text: p.text)
        else
          TextSpan(text: p.text, style: link, recognizer: _recognizer(p.onTap!)),
    ];
    return Text.rich(TextSpan(style: style, children: spans));
  }

  TapGestureRecognizer _recognizer(VoidCallback onTap) {
    final r = TapGestureRecognizer()..onTap = onTap;
    _recognizers.add(r);
    return r;
  }
}
