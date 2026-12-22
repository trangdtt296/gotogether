import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/app/env/app_env.dart';
import 'package:gotogether/core/network/api_client.dart';

AppEnv _env({Duration? timeout}) => AppEnv(
  flavor: AppFlavor.dev,
  apiBaseUrl: 'http://test',
  webBaseUrl: 'http://web.test',
  googleServerClientId: '',
  googleIosClientId: '',
  appleSignInEnabled: false,
  apiTimeout: timeout ?? AppEnv.defaultApiTimeout,
);

void main() {
  test('Mặc định chờ API 20 giây', () {
    final container = ProviderContainer(overrides: [appEnvProvider.overrideWithValue(_env())]);
    addTearDown(container.dispose);

    expect(container.read(dioProvider).options.receiveTimeout, const Duration(seconds: 20));
  });

  test(
    'Bản chạy trên Render chờ API lâu hơn theo API_TIMEOUT_SECONDS (máy chủ đang khởi động)',
    () {
      final container = ProviderContainer(
        overrides: [appEnvProvider.overrideWithValue(_env(timeout: const Duration(seconds: 180)))],
      );
      addTearDown(container.dispose);

      expect(container.read(dioProvider).options.receiveTimeout, const Duration(seconds: 180));
    },
  );
}
