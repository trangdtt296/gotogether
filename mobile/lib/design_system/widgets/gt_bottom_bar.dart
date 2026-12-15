import 'package:gotogether/design_system/tokens/gt_tokens.g.dart';
import 'package:material_ui/material_ui.dart';

/// Vùng nút cố định dưới đáy màn hình (nút chính, thông báo ngắn kèm nút). Một kiểu duy nhất cho
/// mọi màn hình: không nền, không đường viền, lề 24 hai bên, tránh vùng an toàn của máy.
class GtBottomBar extends StatelessWidget {
  const GtBottomBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(GtSpace.s6, GtSpace.s3, GtSpace.s6, GtSpace.s4),
      child: child,
    ),
  );
}
