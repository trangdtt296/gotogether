import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/state/provider_retry.dart';
import 'package:gotogether/features/profile/data/profile_api.dart';
import 'package:gotogether/features/profile/domain/profile_models.dart';
import 'package:gotogether/features/profile/presentation/controllers/app41_edit_profile_controller.dart';

class _FakeApi implements ProfileApi {
  DioException? updateError;
  UpdateProfileRequest? sent;

  @override
  Future<Profile> getProfile() async => const Profile(
    displayName: 'Minh Anh',
    birthDate: '2005-08-12',
    gender: Gender.female,
    mainCityId: 1,
    profileCompleted: true,
  );

  @override
  Future<List<City>> listCities() async => const [
    City(id: 1, code: 'HN', name: 'Hà Nội', shortName: 'Hà Nội'),
    City(id: 2, code: 'HCM', name: 'TP.HCM', shortName: 'HCM'),
  ];

  @override
  Future<Profile> updateProfile(UpdateProfileRequest body) async {
    final error = updateError;
    if (error != null) throw error;
    sent = body;
    return const Profile(displayName: 'x');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

DioException _networkError() =>
    DioException(requestOptions: RequestOptions(), type: DioExceptionType.connectionError);

void main() {
  late _FakeApi api;
  late ProviderContainer container;

  setUp(() {
    api = _FakeApi();
    container = ProviderContainer.test(
      retry: noProviderRetry,
      overrides: [profileApiProvider.overrideWithValue(api)],
    );
  });

  App41EditProfileController controller() =>
      container.read(app41EditProfileControllerProvider.notifier);
  App41State state() => container.read(app41EditProfileControllerProvider);

  Future<void> loaded() async {
    container.listen(app41EditProfileControllerProvider, (_, _) {});
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
  }

  test('Luồng chính 1, BR-02: điền sẵn hồ sơ, chưa có thay đổi thì không lưu được', () async {
    await loaded();
    expect(state().loadStatus, EditLoadStatus.ready);
    expect(state().gender, Gender.female);
    expect(state().cityId, 1);
    expect(state().isDirty, isFalse);
    expect(state().canSave, isFalse);
  });

  test('BR-02: đổi tên, giới tính, thành phố thì bật nút Lưu; đổi lại như cũ thì tắt', () async {
    await loaded();
    controller().onNameChanged('Minh Anh Mới');
    expect(state().canSave, isTrue);
    // Chỉ khác khoảng trắng thừa: không tính là thay đổi
    controller().onNameChanged('  Minh   Anh ');
    expect(state().canSave, isFalse);

    controller().setGender(Gender.male);
    expect(state().canSave, isTrue);
    controller().setGender(Gender.female);
    controller().setCity(2);
    expect(state().canSave, isTrue);
    controller().setCity(1);
    expect(state().canSave, isFalse);
  });

  test('E1: tên không hợp lệ thì hiện lỗi dưới ô, không gửi lên máy chủ', () async {
    await loaded();
    controller().onNameChanged('A');
    final effect = await controller().submit('A');

    expect(effect, isA<EditFieldError>());
    expect((effect as EditFieldError).field, EditProfileField.name);
    expect(state().nameError, isNotNull);
    expect(api.sent, isNull);
  });

  test('AC-01: lưu thành công gửi tên đã chuẩn hóa, không có ngày sinh, rồi cho thoát', () async {
    await loaded();
    controller().onNameChanged('Minh  Anh Mới');
    controller().setCity(2);
    final effect = await controller().submit('  Minh  Anh Mới ');

    expect(effect, isA<EditSaved>());
    expect(state().saved, isTrue);
    expect(api.sent?.displayName, 'Minh Anh Mới');
    expect(api.sent?.mainCityId, 2);
    expect(api.sent?.avatarAction, AvatarAction.keep);
    expect(api.sent?.toJson().containsKey('birthDate'), isFalse);
  });

  test('E2: mất mạng khi lưu thì banner MSG-47-01, giữ nội dung đang sửa', () async {
    await loaded();
    api.updateError = _networkError();
    controller().onNameChanged('Tên khác');
    final effect = await controller().submit('Tên khác');

    expect(effect, isA<EditNoEffect>());
    expect(state().banner, ErrorBanner.network);
    expect(state().nameChanged, isTrue);
    expect(state().saved, isFalse);
  });

  test('Xóa ảnh hiện có thì tính là thay đổi', () async {
    container.listen(app41EditProfileControllerProvider, (_, _) {});
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
    controller().removePhoto();
    expect(state().canSave, isTrue);
  });
}
