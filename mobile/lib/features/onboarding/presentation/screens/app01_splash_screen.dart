/// APP-01 Màn hình chờ – docs/srs/APP-01.md
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/core/version/app_version.dart';
import 'package:gotogether/design_system/tokens/gt_tokens.g.dart';
import 'package:gotogether/design_system/widgets/gt_loading_dots.dart';
import 'package:gotogether/features/onboarding/presentation/controllers/app01_splash_controller.dart';
import 'package:gotogether/features/onboarding/presentation/widgets/splash_logo.dart';
import 'package:gotogether/features/system_status/presentation/controllers/system_overlay_controller.dart';
import 'package:material_ui/material_ui.dart';

/// APP-01 BR-09: màn chờ luôn dùng bảng màu sáng (nền kem), không đổi theo dark mode.
const GtColors _c = GtColors.light;

class App01SplashScreen extends ConsumerStatefulWidget {
  const App01SplashScreen({super.key});

  @override
  ConsumerState<App01SplashScreen> createState() => _App01SplashScreenState();
}

class _App01SplashScreenState extends ConsumerState<App01SplashScreen> with WidgetsBindingObserver {
  bool _pausedWhileChecking = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(Future.microtask(() => ref.read(app01SplashControllerProvider.notifier).start()));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // APP-01 AC-04: đưa app xuống nền khi đang ở APP-01, mở lại chạy lại bước đọc phiên cục bộ.
    final current = ref.read(app01SplashControllerProvider);
    if (current.target != null) return;
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      _pausedWhileChecking = true;
    } else if (state == AppLifecycleState.resumed && _pausedWhileChecking) {
      _pausedWhileChecking = false;
      unawaited(ref.read(app01SplashControllerProvider.notifier).restartOnResume());
    }
  }

  @override
  Widget build(BuildContext context) {
    final version = ref.watch(appVersionProvider);

    ref.listen(app01SplashControllerProvider, (prev, next) {
      final target = next.target;
      if (target == null || prev?.target == target) return;
      // APP-01 BR-08: dùng go() thay vì push() để không Back lại APP-01.
      context.go(target.path, extra: target.notice);
      // APP-01 BR-11: gọi ngầm cấu hình hệ thống SAU KHI đã sang màn hình kế tiếp.
      unawaited(ref.read(systemOverlayControllerProvider.notifier).refreshConfig());
    });

    // APP-01 AC-03: màn đầu tiên nên bấm Back (Android) thoát app bình thường.
    return Scaffold(
      // APP-01 BR-09: luôn dùng nền kem sáng #FFF8EE, không đổi theo dark mode.
      backgroundColor: _c.surfacePage,
      body: SafeArea(
        child: SizedBox.expand(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                const Spacer(flex: 3),
                const SplashLogo(),
                const SizedBox(height: 16),
                const _BrandTitle(),
                const SizedBox(height: 36),
                Semantics(label: 'Đang tải', liveRegion: true, child: const GtLoadingDots()),
                const Spacer(flex: 2),
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(
                    'Phiên bản $version',
                    style: TextStyle(
                      color: _c.textSecondary,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BrandTitle extends StatelessWidget {
  const _BrandTitle();

  @override
  Widget build(BuildContext context) {
    // APP-01 §11: trình đọc màn hình đọc "GoTogether. Tuần này mình đi đâu?"
    return Semantics(
      label: 'GoTogether. Tuần này mình đi đâu?',
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              style: const TextStyle(
                fontFamily: GtFonts.display,
                fontSize: 42,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.84,
                height: 1,
              ),
              children: [
                TextSpan(
                  text: 'Go',
                  style: TextStyle(color: _c.action),
                ),
                TextSpan(
                  text: 'Together',
                  style: TextStyle(color: _c.textPrimary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Tuần này mình đi đâu?',
            textAlign: TextAlign.center,
            style: TextStyle(color: _c.textSecondary, fontSize: 18, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
