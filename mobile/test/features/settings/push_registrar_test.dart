import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/core/auth/session_repository.dart';
import 'package:gotogether/core/platform/client_platform.dart';
import 'package:gotogether/core/push/push_messaging.dart';
import 'package:gotogether/core/version/app_version.dart';
import 'package:gotogether/features/auth/data/login_device_provider.dart';
import 'package:gotogether/features/auth/domain/login_models.dart';
import 'package:gotogether/features/settings/data/push_registrar.dart';
import 'package:gotogether/features/settings/data/settings_api.dart';
import 'package:gotogether/features/settings/domain/account_models.dart';
import 'package:mocktail/mocktail.dart';

class _Push extends Mock implements PushMessaging;

class _Api extends Mock implements SettingsApi;

class _Session extends Mock implements SessionRepository;

const _permissions = MethodChannel('flutter.baseflow.com/permissions/methods');
const _denied = 0;
const _granted = 1;

void main() {
  late int permission;
  late _Push push;
  late _Api api;

  setUpAll(
    () => registerFallbackValue(
      const RegisterDeviceRequest(deviceId: 'x', platform: ClientPlatform.android, pushToken: 'x'),
    ),
  );

  setUp(() {
    permission = _denied;
    push = _Push();
    api = _Api();
    final registrations = StreamController<String>.broadcast(sync: true);
    addTearDown(registrations.close);
    when(() => push.isAvailable).thenReturn(true);
    when(() => push.registrations).thenAnswer((_) => registrations.stream);
    when(push.register).thenAnswer((_) async => registrations.add('fid-1'));
    when(() => api.registerDevice(any())).thenAnswer((_) async {});
  });

  Future<void> start(WidgetTester tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      _permissions,
      (_) async => permission,
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(_permissions, null),
    );
    final session = _Session();
    when(session.hasSession).thenAnswer((_) async => true);
    final container = ProviderContainer(
      overrides: [
        pushMessagingProvider.overrideWithValue(push),
        settingsApiProvider.overrideWithValue(api),
        sessionRepositoryProvider.overrideWithValue(session),
        appVersionProvider.overrideWithValue('0.1.0'),
        loginDeviceProvider.overrideWith(
          (_) async => const LoginDevice(
            deviceId: 'd1',
            deviceName: 'Máy',
            platform: ClientPlatform.android,
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.read(pushRegistrarProvider);
    await tester.pumpAndSettle();
  }

  Future<void> leaveAndReturn(WidgetTester tester) async {
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
  }

  testWidgets('AT-15 (APP-06): cho phép thông báo khi app đang mở thì máy được đăng ký ngay', (
    tester,
  ) async {
    await start(tester);
    verifyNever(() => api.registerDevice(any()));

    // Hộp thoại quyền (hoặc Cài đặt điện thoại) đóng lại, app chạy tiếp
    permission = _granted;
    await leaveAndReturn(tester);
    final sent = verify(() => api.registerDevice(captureAny())).captured.single;
    expect((sent as RegisterDeviceRequest).pushToken, 'fid-1');

    // Đã đăng ký rồi thì không gửi lại mỗi lần quay lại app
    await leaveAndReturn(tester);
    verifyNever(() => api.registerDevice(any()));
  });

  testWidgets('APP-06: gửi mã lên máy chủ lỗi thì quay lại app sẽ thử lại', (tester) async {
    permission = _granted;
    when(() => api.registerDevice(any())).thenThrow(Exception('mất mạng'));
    await start(tester);
    verify(() => api.registerDevice(any())).called(1);

    when(() => api.registerDevice(any())).thenAnswer((_) async {});
    await leaveAndReturn(tester);
    verify(() => api.registerDevice(any())).called(1);
  });
}
