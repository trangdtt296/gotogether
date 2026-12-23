import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/app/app.dart';
import 'package:gotogether/app/env/app_env.dart';
import 'package:gotogether/core/design/app_design.dart';
import 'package:gotogether/core/state/provider_retry.dart';
import 'package:gotogether/core/storage/local_prefs_storage.dart';
import 'package:gotogether/core/storage/token_storage.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

class _BrokenPrefs extends LocalPrefsStorage {
  _BrokenPrefs() : super(const FlutterSecureStorage());

  @override
  Future<String?> readDesign() async => throw StateError('BAD_DECRYPT');

  @override
  Future<void> saveDesign(String id) async => throw StateError('BAD_DECRYPT');
}

const _env = AppEnv(
  flavor: AppFlavor.prod,
  apiBaseUrl: 'http://test',
  webBaseUrl: 'http://test',
  googleServerClientId: '',
  googleIosClientId: '',
  appleSignInEnabled: false,
);

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test('AT-27 (APP-42): mở lại app vẫn giữ bộ đã chọn, kể cả sau khi xóa phiên', () async {
    final first = ProviderContainer.test();
    await first.read(appDesignProvider.notifier).choose(GtDesign.matcha);
    await first.read(tokenStorageProvider).clear();

    final reopened = ProviderContainer.test();
    await reopened.read(appDesignProvider.notifier).restore();

    expect(reopened.read(appDesignProvider), GtDesign.matcha);
  });

  test('AT-28 (APP-42): chưa chọn, mã lạ hoặc đọc lỗi thì dùng bộ Cam nắng', () async {
    Future<GtDesign> restored(ProviderContainer container) => container
        .read(appDesignProvider.notifier)
        .restore()
        .then((_) => container.read(appDesignProvider));

    expect(await restored(ProviderContainer.test()), GtDesign.sunset);
    FlutterSecureStorage.setMockInitialValues({'design': 'removed'});
    expect(await restored(ProviderContainer.test()), GtDesign.sunset);

    final broken = ProviderContainer.test(
      overrides: [localPrefsStorageProvider.overrideWithValue(_BrokenPrefs())],
    );
    expect(await restored(broken), GtDesign.sunset);
    // Lưu lỗi vẫn đổi được trong lần mở này
    await broken.read(appDesignProvider.notifier).choose(GtDesign.violet);
    expect(broken.read(appDesignProvider), GtDesign.violet);
  });

  testWidgets('AT-26 (APP-42): đổi bộ giao diện thì cả app đổi màu ngay', (tester) async {
    final container = ProviderContainer.test(
      retry: noProviderRetry,
      overrides: [appEnvProvider.overrideWithValue(_env)],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const GoTogetherApp()),
    );
    await tester.pump();
    GtColors colors() => tester.element(find.byType(Scaffold).first).gt;
    expect(colors().action, GtColors.light.action);

    await container.read(appDesignProvider.notifier).choose(GtDesign.violet);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(colors().action, GtColors.violet.action);
  });
}
