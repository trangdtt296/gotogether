import 'dart:math' as math;

import 'package:gotogether/design_system/tokens/gt_tokens.g.dart';
import 'package:gotogether/design_system/widgets/gt_button.dart';
import 'package:material_ui/material_ui.dart';

/// Hai nút ngang hàng: đặt cạnh nhau khi cả hai nhãn hiện đủ chữ, không đủ chỗ (máy hẹp, chữ hệ
/// thống lớn) thì xếp dọc, nút chính ở trên. Dùng thay cho Row hai GtButton để nhãn không bị "…".
class GtButtonPair extends StatelessWidget {
  const GtButtonPair({
    super.key,
    required this.first,
    required this.second,
    this.spacing = GtSpace.s2,
  });

  /// Bên trái khi đặt cạnh nhau.
  final GtButton first;
  final GtButton second;
  final double spacing;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final widest = math.max(first.fullLabelWidth(context), second.fullLabelWidth(context));
      if (widest * 2 + spacing <= constraints.maxWidth) {
        return Row(
          children: [
            Expanded(child: first),
            SizedBox(width: spacing),
            Expanded(child: second),
          ],
        );
      }
      final secondOnTop =
          first.variant == GtButtonVariant.secondary && second.variant != GtButtonVariant.secondary;
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (secondOnTop) second else first,
          SizedBox(height: spacing),
          if (secondOnTop) first else second,
        ],
      );
    },
  );
}
