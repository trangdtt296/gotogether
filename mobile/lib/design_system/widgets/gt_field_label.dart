import 'package:gotogether/design_system/theme/gt_theme.dart';
import 'package:gotogether/design_system/tokens/gt_tokens.g.dart';
import 'package:material_ui/material_ui.dart';

/// Nhãn ô nhập dùng chung cho form có dấu * bắt buộc (APP-05): cùng kiểu nhãn của `GtTextField`.
class GtFieldLabel extends StatelessWidget {
  const GtFieldLabel(this.text, {super.key, this.required = false});

  final String text;
  final bool required;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final style = GtTextStyles.overline.copyWith(letterSpacing: 0, color: c.textSecondary);
    return Text.rich(
      TextSpan(
        text: text,
        children: [
          if (required)
            TextSpan(
              text: ' *',
              style: style.copyWith(color: c.dangerText),
            ),
        ],
      ),
      style: style,
    );
  }
}
