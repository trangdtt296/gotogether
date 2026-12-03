import 'package:gotogether/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Nút quay lại tròn 48dp, nền trắng, viền mảnh: dùng chung cho các màn hình đăng ký / xác thực
/// (APP-49 STT 1, APP-04 STT 1).
class AuthBackButton extends StatelessWidget {
  const AuthBackButton({super.key, required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surfaceCard,
        shape: BoxShape.circle,
        border: Border.all(color: c.borderDefault, width: 2),
      ),
      child: GtIconButton(
        icon: GtIconName.chevronRight,
        tooltip: 'Quay lại',
        flipX: true,
        onPressed: onPressed,
      ),
    );
  }
}
