import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/core/error/app_failure.dart';
import 'package:gotogether/core/state/provider_retry.dart';
import 'package:gotogether/features/system_status/data/system_status_api.dart';
import 'package:gotogether/features/system_status/domain/health_status.dart';
import 'package:gotogether/features/system_status/presentation/controllers/health_status_controller.dart';
import 'package:mocktail/mocktail.dart';

class _MockSystemStatusApi extends Mock implements SystemStatusApi;

void main() {
  late _MockSystemStatusApi api;

  setUp(() => api = _MockSystemStatusApi());

  /// Tạo container SAU khi đã stub [api]: provider gọi API ngay khi được lắng nghe.
  /// `listen` giữ provider autoDispose sống trong lúc test.
  ProviderContainer createContainer() => ProviderContainer.test(
    retry: noProviderRetry,
    overrides: [systemStatusApiProvider.overrideWithValue(api)],
  )..listen(healthStatusProvider, (_, _) {});

  test('Backend trả UP thì healthStatus là UP', () async {
    when(
      () => api.health(),
    ).thenAnswer((_) async => const HealthStatus(status: 'UP', env: 'dev', version: '0.1.0'));

    final status = await createContainer().read(healthStatusProvider.future);

    expect(status.isUp, isTrue);
    expect(status.env, 'dev');
  });

  test('Mất kết nối thì trả AppFailure loại network (MSG-47-01), không tự gọi lại', () async {
    when(() => api.health()).thenThrow(
      DioException(
        requestOptions: RequestOptions(path: '/public/health'),
        type: DioExceptionType.connectionError,
      ),
    );

    await expectLater(
      createContainer().read(healthStatusProvider.future),
      throwsA(isA<AppFailure>().having((f) => f.kind, 'kind', FailureKind.network)),
    );
    verify(() => api.health()).called(1);
  });

  test('HealthStatus.fromJson thiếu trường thì dùng mặc định', () {
    final s = HealthStatus.fromJson(const {'status': 'UP'});
    expect(s.isUp, isTrue);
    expect(s.version, '');
  });
}
