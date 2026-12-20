import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/core/storage/local_prefs_storage.dart';
import 'package:gotogether/features/groups/data/groups_api.dart';
import 'package:gotogether/features/groups/domain/group_models.dart';
import 'package:gotogether/features/groups/presentation/controllers/app14_join_controller.dart';
import 'package:mocktail/mocktail.dart';

class _Api extends Mock implements GroupsApi;

class _Prefs extends LocalPrefsStorage {
  _Prefs() : super(const FlutterSecureStorage());

  @override
  Future<String> readOrCreateDeviceId() async => 'device-1';
}

const _preview = GroupPreview(
  id: 3,
  name: 'Nhóm C',
  memberCount: 3,
  cityId: 1,
  cityName: 'Hà Nội',
  leaderName: 'Gia Hân',
  alreadyMember: false,
);

void main() {
  setUpAll(() => registerFallbackValue(const JoinGroupRequest(code: '', deviceId: '')));

  test('AT-01 (APP-14): đã đổi nhóm trong tuần thì hiện thông báo giới hạn, không tạo yêu cầu; '
      'sang tuần sau gửi được', () async {
    const limit = 'Mỗi tuần bạn chỉ được đổi nhóm 1 lần ở mỗi thành phố.';
    final api = _Api();
    when(() => api.previewJoin(any())).thenAnswer((_) async => _preview);
    when(() => api.requestJoin(any())).thenThrow(
      DioException(
        requestOptions: RequestOptions(),
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: RequestOptions(),
          statusCode: 409,
          data: {'code': 'ERR_CONFLICT', 'detail': limit},
        ),
      ),
    );
    final c = ProviderContainer.test(
      overrides: [
        groupsApiProvider.overrideWithValue(api),
        localPrefsStorageProvider.overrideWithValue(_Prefs()),
      ],
    )..listen(app14JoinControllerProvider, (_, _) {});
    final controller = c.read(app14JoinControllerProvider.notifier);
    await controller.find('ABC123');

    final blocked = await controller.send();

    // SRS ghi MSG-14-11 nhưng mã này đang trùng "Nhóm đã đủ người" (docs/ba-notes.md)
    expect((blocked as JoinAlert).body, limit);
    expect(c.read(app14JoinControllerProvider).sent, isFalse);

    // Tuần sau máy chủ nhận yêu cầu
    when(() => api.requestJoin(any())).thenAnswer((_) async => _preview);
    expect(await controller.send(), isA<JoinDone>());
    expect(c.read(app14JoinControllerProvider).sent, isTrue);
  });
}
