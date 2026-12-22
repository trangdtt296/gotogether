import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:gotogether/core/error/app_failure.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/permissions/app_permissions.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/checkins/data/checkins_api.dart';
import 'package:gotogether/features/checkins/domain/checkin_models.dart';
import 'package:gotogether/features/checkins/presentation/controllers/app17_checkin_controller.dart';
import 'package:gotogether/features/checkins/presentation/screens/app17_checkin_screen.dart';
import 'package:gotogether/features/missions/domain/mission_models.dart';

class _Permissions implements AppPermissions {
  _Permissions(this.state);
  final AppPermissionState state;

  @override
  Future<AppPermissionState> read(AppPermission p, {bool deniedInSession = false}) async => state;

  @override
  Future<AppPermissionState> request(AppPermission p) async => state;

  @override
  Future<bool> openSettings() async => true;

  @override
  Future<Map<AppPermission, AppPermissionState>> readAll() async => {};

  @override
  Future<bool> allGranted() async => true;
}

class _Api implements CheckinsApi {
  _Api({this.error});
  final DioException? error;
  Map<String, dynamic>? sent;

  @override
  Future<SubmitResult> submit(int attemptId, int faceCount, MultipartFile photo) =>
      throw UnimplementedError();

  @override
  Future<CheckinResult> checkin(int missionId, Map<String, dynamic> body) async {
    sent = body;
    if (error != null) throw error!;
    return CheckinResult(
      attemptId: 9,
      checkinAt: DateTime.utc(2026, 12, 15),
      submitDeadlineAt: DateTime.utc(2026, 12, 15, 0, 2),
      distanceM: 20,
    );
  }
}

Position _pos(double accuracy, {bool mocked = false}) => Position(
  latitude: 10.7769,
  longitude: 106.7009,
  timestamp: DateTime.utc(2026, 12, 15),
  accuracy: accuracy,
  altitude: 0,
  altitudeAccuracy: 0,
  heading: 0,
  headingAccuracy: 0,
  speed: 0,
  speedAccuracy: 0,
  isMocked: mocked,
);

MissionDetail _mission({int? radius = 100}) => MissionDetail(
  id: 10,
  cityId: 1,
  cityName: 'TP.HCM',
  title: 'Cà phê',
  description: 'x',
  difficulty: GtDifficulty.easy,
  points: 1,
  singlePoint: true,
  deadline: DateTime.utc(2026, 12, 20),
  groupStatus: MissionGroupStatus.ready,
  latitude: 10.7769,
  longitude: 106.7009,
  radiusM: radius,
);

void main() {
  late StreamController<Position> positions;

  setUp(() => positions = StreamController<Position>.broadcast());
  tearDown(() => positions.close());

  ProviderContainer container(_Api api, {AppPermissionState perm = AppPermissionState.granted}) {
    final c = ProviderContainer(
      overrides: [
        appPermissionsProvider.overrideWithValue(_Permissions(perm)),
        checkinPositionSourceProvider.overrideWithValue(() => positions.stream),
        checkinsApiProvider.overrideWithValue(api),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 20));

  test('V-01 (APP-17): thiếu quyền vị trí chính xác thì không đọc vị trí', () async {
    final c = container(_Api(), perm: AppPermissionState.approximate)
      ..listen(app17CheckinProvider(10), (_, _) {});
    await settle();
    positions.add(_pos(5));
    await settle();
    expect(c.read(app17CheckinProvider(10)).permission, AppPermissionState.approximate);
    expect(c.read(app17CheckinProvider(10)).fix, isNull);
  });

  test('V-02 (APP-17): sai số trên 50 m thì chưa đủ chính xác', () async {
    final c = container(_Api())..listen(app17CheckinProvider(10), (_, _) {});
    await settle();
    positions.add(_pos(80));
    await settle();
    expect(c.read(app17CheckinProvider(10)).preciseEnough, isFalse);
    positions.add(_pos(12));
    await settle();
    expect(c.read(app17CheckinProvider(10)).preciseEnough, isTrue);
  });

  test('AC-01 (APP-17): gửi vị trí, độ chính xác và nhóm lên máy chủ', () async {
    final api = _Api();
    final c = container(api)..listen(app17CheckinProvider(10), (_, _) {});
    await settle();
    positions.add(_pos(12));
    await settle();
    final result = await c.read(app17CheckinProvider(10).notifier).submit(7);
    expect(result?.attemptId, 9);
    expect(api.sent?['groupId'], 7);
    expect(api.sent?['accuracyM'], 12);
  });

  test('AT-01 (APP-17): sát hạn chót tuần thì máy chủ từ chối MSG-21-12, không có lượt nào để '
      'bắt đầu đồng hồ', () async {
    final api = _Api(
      error: DioException(
        requestOptions: RequestOptions(),
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: RequestOptions(),
          statusCode: 409,
          data: {'code': MsgCode.MSG_21_12},
        ),
      ),
    );
    final c = container(api)..listen(app17CheckinProvider(10), (_, _) {});
    await settle();
    positions.add(_pos(12));
    await settle();

    expect(await c.read(app17CheckinProvider(10).notifier).submit(7), isNull);

    expect(failureCode(c.read(app17CheckinProvider(10)).failure!), MsgCode.MSG_21_12);
  });

  test('V-09 (APP-17): mất mạng thì hiện MSG-17-04', () async {
    final api = _Api(
      error: DioException(requestOptions: RequestOptions(), type: DioExceptionType.connectionError),
    );
    final c = container(api)..listen(app17CheckinProvider(10), (_, _) {});
    await settle();
    positions.add(_pos(12));
    await settle();
    expect(await c.read(app17CheckinProvider(10).notifier).submit(7), isNull);
    expect(failureCode(c.read(app17CheckinProvider(10)).failure!), MsgCode.MSG_17_04);
  });

  test('AC-01 (APP-17): máy chủ lỗi thì hiện MSG-17-03, bị từ chối thì giữ mã MSG-21', () {
    expect(failureCode(const AppFailure(kind: FailureKind.server)), MsgCode.MSG_17_03);
    expect(
      failureCode(const AppFailure(kind: FailureKind.server, msgCode: MsgCode.MSG_21_12)),
      MsgCode.MSG_21_12,
    );
  });

  test('V-03 (APP-17): nút chỉ bật khi trong bán kính của nhiệm vụ', () {
    const near = CheckinFix(latitude: 10.7769, longitude: 106.7009, accuracyM: 5, mocked: false);
    const far = CheckinFix(latitude: 10.7869, longitude: 106.7009, accuracyM: 5, mocked: false);
    expect(checkinInRange(_mission(), near), isTrue);
    expect(checkinInRange(_mission(), far), isFalse);
    expect(checkinDistanceM(_mission(), far)!.round(), closeTo(1111, 5));
  });
}
