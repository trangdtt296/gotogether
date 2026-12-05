/// APP-06 Xin quyền truy cập – docs/srs/APP-06.md
///
/// Khung đích điều hướng sau APP-05 (bước 2 trên 2). Chưa làm: 3 thẻ quyền vị trí / camera / thông
/// báo, nút "Cho phép", bỏ qua màn khi đã đủ 3 quyền (BR-01) – làm ở ticket APP-06.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/storage/local_prefs_storage.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/onboarding/presentation/widgets/onboarding_step_header.dart';
import 'package:material_ui/material_ui.dart';

class App06PermissionsScreen extends ConsumerWidget {
  const App06PermissionsScreen({super.key});

  /// BR-02: "Bắt đầu chơi" luôn bấm được; sang màn hình của link đang chờ, không có thì APP-07.
  Future<void> _start(BuildContext context, WidgetRef ref) async {
    final link = await ref.read(localPrefsStorageProvider).consumePendingDeepLink();
    if (!context.mounted) return;
    context.go(link != null && link.isNotEmpty ? link : Routes.app07Home);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.gt;
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: c.surfacePage,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(GtSpace.s6, GtSpace.s4, GtSpace.s6, GtSpace.s4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // TODO(APP-06): thay tiêu đề, mô tả, thẻ quyền theo SRS APP-06
                const OnboardingStepHeader(
                  step: 2,
                  title: 'Sẵn sàng đi chơi',
                  description: 'Phần xin quyền vị trí, camera và thông báo đang được phát triển.',
                ),
                const Spacer(),
                GtButton(label: 'Bắt đầu chơi', onPressed: () => _start(context, ref)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
