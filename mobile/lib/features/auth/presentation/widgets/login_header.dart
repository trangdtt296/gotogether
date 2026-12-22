import 'dart:math' as math;

import 'package:gotogether/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Đầu màn hình APP-03: logo (STT 1), tiêu đề (STT 2), mô tả (STT 3).
class LoginHeader extends StatelessWidget {
  const LoginHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Logo con tem nghiêng nhẹ như wireframe
        Transform.rotate(
          angle: -6 * math.pi / 180,
          child: const GtLogo(size: 56, showWordmark: false),
        ),
        const SizedBox(height: GtSpace.s5),
        Semantics(
          header: true,
          child: Text('Chào bạn!', style: GtTextStyles.displayXl.copyWith(color: c.textPrimary)),
        ),
        const SizedBox(height: GtSpace.s2),
        Text(
          'Đăng nhập để cùng nhóm đi chơi.',
          style: GtTextStyles.bodyMd.copyWith(color: c.textSecondary),
        ),
      ],
    );
  }
}

/// Phân cách "hoặc" (STT 10).
class LoginOrDivider extends StatelessWidget {
  const LoginOrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final line = Expanded(child: Container(height: 1.5, color: c.borderDefault));
    return Row(
      children: [
        line,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: GtSpace.s3),
          child: Text('hoặc', style: GtTextStyles.bodySm.copyWith(color: c.textSecondary)),
        ),
        line,
      ],
    );
  }
}
