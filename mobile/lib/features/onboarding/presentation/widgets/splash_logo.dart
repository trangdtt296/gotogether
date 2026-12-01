import 'dart:math' as math;

import 'package:gotogether/design_system/tokens/gt_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Logo chữ G nghiêng trên nền trắng + chữ GoTogether.
class SplashLogo extends StatelessWidget {
  const SplashLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Transform.rotate(
          angle: -6 * math.pi / 180,
          child: Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(26),
            ),
            alignment: Alignment.center,
            child: const Text(
              'G',
              style: TextStyle(color: GtColors.red, fontSize: 56, fontWeight: FontWeight.w900),
            ),
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'GoTogether',
          style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w900),
        ),
      ],
    );
  }
}
