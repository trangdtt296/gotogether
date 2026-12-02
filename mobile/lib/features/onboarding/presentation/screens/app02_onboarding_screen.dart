/// APP-02 Giới thiệu cách chơi – docs/srs/APP-02.md
///
/// Khung đích điều hướng từ APP-01; giao diện đầy đủ làm ở KAN-23.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/storage/local_prefs_storage.dart';
import 'package:gotogether/design_system/widgets/gt_button.dart';
import 'package:material_ui/material_ui.dart';

class App02OnboardingScreen extends ConsumerWidget {
  const App02OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'APP-02 Giới thiệu cách chơi – đang phát triển',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 24),
              GtButton(
                label: 'Bắt đầu',
                onPressed: () async {
                  await ref.read(localPrefsStorageProvider).markOnboardingSeen();
                  if (context.mounted) context.go(Routes.app03Login);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
