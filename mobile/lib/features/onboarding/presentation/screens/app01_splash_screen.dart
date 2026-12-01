/// APP-01 Màn hình chờ – docs/srs/APP-01.md
///
/// Khung source base: hiện logo, gọi health để kiểm tra kết nối backend.
/// Luồng điều hướng đầy đủ (đọc phiên đăng nhập, APP-02 / APP-03 / APP-07) làm ở task APP-01.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/design_system/tokens/gt_colors.dart';
import 'package:gotogether/design_system/widgets/gt_loading_dots.dart';
import 'package:gotogether/design_system/widgets/gt_network_banner.dart';
import 'package:gotogether/features/onboarding/presentation/widgets/splash_logo.dart';
import 'package:gotogether/features/system_status/presentation/controllers/health_status_controller.dart';
import 'package:material_ui/material_ui.dart';

class App01SplashScreen extends ConsumerWidget {
  const App01SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final health = ref.watch(healthStatusProvider);
    return Scaffold(
      backgroundColor: GtColors.red,
      body: Stack(
        children: [
          const Center(child: SplashLogo()),
          Positioned(
            left: 0,
            right: 0,
            bottom: 96,
            child: Center(
              child: health.when(
                loading: () => const GtLoadingDots(color: Colors.white),
                data: (s) => _StatusText(
                  text: 'Backend ${s.status} · ${s.env} · v${s.version}',
                  onContinue: () => context.go(Routes.app07Home),
                ),
                error: (_, _) => const SizedBox.shrink(),
              ),
            ),
          ),
          if (health.hasError)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: GtNetworkBanner(
                message: 'Không kết nối được máy chủ.',
                onRetry: () => ref.invalidate(healthStatusProvider),
              ),
            ),
        ],
      ),
    );
  }
}

class _StatusText extends StatelessWidget {
  const _StatusText({required this.text, required this.onContinue});

  final String text;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          text,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
        ),
        TextButton(
          onPressed: onContinue,
          child: const Text('Tiếp tục', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }
}
