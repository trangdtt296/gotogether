import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/error/app_failure.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/platform/client_platform.dart';
import 'package:gotogether/core/state/provider_retry.dart';
import 'package:gotogether/core/storage/token_storage.dart';
import 'package:gotogether/features/auth/data/auth_api.dart';
import 'package:gotogether/features/auth/data/login_device_provider.dart';
import 'package:gotogether/features/auth/domain/login_models.dart';
import 'package:gotogether/features/auth/domain/register_models.dart';
import 'package:gotogether/features/auth/presentation/controllers/app52_register_credentials_controller.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthApi extends Mock implements AuthApi;

/// Lưu token trong bộ nhớ thay cho Keychain / Keystore.
class _MemoryTokens extends TokenStorage {
  _MemoryTokens() : super(const FlutterSecureStorage());

  String? access;
  String? refresh;

  @override
  Future<void> save({required String access, required String refresh}) async {
    this.access = access;
    this.refresh = refresh;
  }
}

/// Ghi lại sự kiện đo lường để kiểm tra tham số (mục 13).
class _FakeAnalytics implements AnalyticsTracker {
  final events = <(String, Map<String, Object?>)>[];

  @override
  void track(String event, [Map<String, Object?> params = const {}]) => events.add((event, params));

  /// Tham số của các lần ghi [event], theo thứ tự.
  List<Map<String, Object?>> paramsOf(String event) => [
    for (final (name, params) in events)
      if (name == event) params,
  ];

  /// Giá trị `result` của các lần ghi `register_complete`.
  List<Object?> get completeResults => [
    for (final params in paramsOf('register_complete')) params['result'],
  ];
}

const _device = LoginDevice(
  deviceId: 'device-1',
  deviceName: 'Pixel 8',
  platform: ClientPlatform.android,
);
const _token = 'verification-token';
const _username = 'minhanh';
const _password = 'Abc@1234';

const _success = LoginResponse(
  result: LoginResult.success,
  tokens: SessionTokens(accessToken: 'access-1', refreshToken: 'refresh-1'),
  newAccount: true,
);

const _msg5201Username = 'Bạn nhập tên đăng nhập nhé.';
const _msg5202 =
    'Tên đăng nhập gồm 4–20 ký tự, chỉ dùng chữ thường không dấu, số và dấu gạch dưới _.';
const _msg5205 =
    'Mật khẩu cần 8–20 ký tự, có chữ hoa, chữ thường, số và ký tự đặc biệt, không chứa dấu cách.';

AppFailure _server(String msgCode, [Map<String, dynamic> params = const {}]) =>
    AppFailure(kind: FailureKind.server, msgCode: msgCode, params: params);

void main() {
  late _MockAuthApi api;
  late _MemoryTokens tokens;
  late _FakeAnalytics analytics;
  late ProviderContainer container;

  setUpAll(() {
    registerFallbackValue(
      const CompleteRegisterRequest(
        verificationToken: _token,
        username: _username,
        password: _password,
        device: _device,
      ),
    );
    registerFallbackValue(const CancelRegisterRequest(verificationToken: _token));
  });

  setUp(() {
    api = _MockAuthApi();
    tokens = _MemoryTokens();
    analytics = _FakeAnalytics();
    container = ProviderContainer.test(
      retry: noProviderRetry,
      overrides: [
        authApiProvider.overrideWithValue(api),
        loginDeviceProvider.overrideWith((ref) async => _device),
        tokenStorageProvider.overrideWithValue(tokens),
        analyticsTrackerProvider.overrideWithValue(analytics),
      ],
    )..listen(app52RegisterCredentialsControllerProvider, (_, _) {});
  });

  App52RegisterCredentialsController controller() =>
      container.read(app52RegisterCredentialsControllerProvider.notifier);

  App52State state() => container.read(app52RegisterCredentialsControllerProvider);

  Future<CredentialsEffect> submit({
    String username = _username,
    String password = _password,
    String? confirm,
  }) => controller().submit(
    verificationToken: _token,
    username: username,
    password: password,
    confirm: confirm ?? password,
  );

  group('Kiểm tra trên máy khi bấm "Hoàn tất đăng ký"', () {
    test('V-01 cả 3 ô trống: MSG-52-01 kèm tên từng ô, cuộn tới ô Tên đăng nhập', () async {
      final effect = await submit(username: '', password: '', confirm: '');

      expect(
        effect,
        isA<CredentialsFieldError>().having((e) => e.field, 'field', CredentialsField.username),
      );
      final s = state();
      expect(s.usernameError, _msg5201Username);
      expect(s.passwordError, 'Bạn nhập mật khẩu nhé.');
      expect(s.confirmError, 'Bạn nhập xác nhận mật khẩu nhé.');
      expect(s.isSubmitting, isFalse);
      expect(analytics.completeResults, ['validation_error']);
      verifyNever(() => api.completeRegister(any()));
    });

    test('V-01 chỉ ô Xác nhận mật khẩu trống: ô lỗi đầu tiên là Xác nhận mật khẩu', () async {
      final effect = await submit(confirm: '');

      expect(
        effect,
        isA<CredentialsFieldError>().having((e) => e.field, 'field', CredentialsField.confirm),
      );
      expect(state().usernameError, isNull);
      expect(state().passwordError, isNull);
      expect(state().confirmError, 'Bạn nhập xác nhận mật khẩu nhé.');
      verifyNever(() => api.completeRegister(any()));
    });

    test('V-02 tên đăng nhập sai định dạng: MSG-52-02', () async {
      final effect = await submit(username: 'abc');

      expect(
        effect,
        isA<CredentialsFieldError>().having((e) => e.field, 'field', CredentialsField.username),
      );
      expect(state().usernameError, _msg5202);
      verifyNever(() => api.completeRegister(any()));
    });

    test('V-04 mật khẩu chưa đạt BR-04: MSG-52-05, ô lỗi đầu tiên là Mật khẩu', () async {
      final effect = await submit(password: 'abc12345');

      expect(
        effect,
        isA<CredentialsFieldError>().having((e) => e.field, 'field', CredentialsField.password),
      );
      expect(state().usernameError, isNull);
      expect(state().passwordError, _msg5205);
      expect(state().confirmError, isNull);
      verifyNever(() => api.completeRegister(any()));
    });

    test('V-04 mật khẩu chứa dấu cách: MSG-52-05', () async {
      await submit(password: 'Abc@ 1234');

      expect(state().passwordError, _msg5205);
    });

    test('V-05 xác nhận mật khẩu không khớp: MSG-52-06', () async {
      final effect = await submit(confirm: 'Abc@12345');

      expect(
        effect,
        isA<CredentialsFieldError>().having((e) => e.field, 'field', CredentialsField.confirm),
      );
      expect(state().confirmError, 'Mật khẩu xác nhận chưa khớp.');
      verifyNever(() => api.completeRegister(any()));
    });

    test('V-02 tên sai định dạng và mật khẩu không khớp: báo cả 2 ô, ô lỗi đầu là Tên', () async {
      final effect = await submit(username: 'ab', confirm: 'khac');

      expect(
        effect,
        isA<CredentialsFieldError>().having((e) => e.field, 'field', CredentialsField.username),
      );
      expect(state().usernameError, _msg5202);
      expect(state().passwordError, isNull);
      expect(state().confirmError, 'Mật khẩu xác nhận chưa khớp.');
    });

    test('V-03 tên đã bị máy chủ báo trùng và chưa sửa: giữ lỗi, không gửi lại', () async {
      when(() => api.completeRegister(any())).thenThrow(_server(MsgCode.MSG_52_04));
      await submit();
      clearInteractions(api);

      final effect = await submit();

      expect(
        effect,
        isA<CredentialsFieldError>().having((e) => e.field, 'field', CredentialsField.username),
      );
      expect(state().usernameError, 'Tên này được GoTogether dành riêng. Bạn chọn tên khác nhé.');
      verifyNever(() => api.completeRegister(any()));
    });
  });

  group('Nhập liệu', () {
    test('E2 dán chuỗi có ký tự không hợp lệ: hiện MSG-52-02 dưới ô Tên đăng nhập', () {
      controller().onUsernameChanged('minhanh', pasteRejected: true);

      expect(state().usernameError, _msg5202);
    });

    test(
      'E2 dán chuỗi bị lọc ký tự nhưng tên còn lại hợp lệ: bấm "Hoàn tất" vẫn gửi lên máy chủ',
      () async {
        when(() => api.completeRegister(any())).thenAnswer((_) async => _success);
        controller().onUsernameChanged(_username, pasteRejected: true);

        final effect = await submit();

        expect(effect, isA<CredentialsRegistered>());
        verify(() => api.completeRegister(any())).called(1);
      },
    );

    test('BR-02 gõ vào ô Tên đăng nhập thì ẩn dòng báo lỗi và tên gợi ý', () async {
      when(() => api.completeRegister(any()))
          .thenThrow(_server(MsgCode.MSG_52_03, {'gợi ý 1': 'minhanh1', 'gợi ý 2': 'minhanh_2'}));
      await submit();
      expect(state().suggestions, isNotEmpty);

      controller().onUsernameChanged('minhanh9');

      expect(state().usernameError, isNull);
      expect(state().suggestions, isEmpty);
    });

    test('BR-04 gõ mật khẩu thì cập nhật điều kiện đạt và ẩn dòng báo lỗi', () async {
      await submit(password: 'abc');
      expect(state().passwordError, _msg5205);

      controller().onPasswordChanged('abcdefgh');
      var rules = state().rules;
      expect(state().passwordError, isNull);
      expect(rules.lengthOk, isTrue);
      expect(rules.complexityOk, isFalse);
      expect(rules.isValid, isFalse);

      controller().onPasswordChanged(_password);
      rules = state().rules;
      expect(rules.lengthOk, isTrue);
      expect(rules.complexityOk, isTrue);
      expect(rules.isValid, isTrue);
    });

    test('BR-05 gõ vào ô Xác nhận mật khẩu thì ẩn dòng báo lỗi', () async {
      await submit(confirm: 'khac');
      expect(state().confirmError, isNotNull);

      controller().onConfirmChanged();

      expect(state().confirmError, isNull);
    });
  });

  group('Gửi máy chủ', () {
    test('BR-07 thành công: lưu phiên trên máy, sang APP-05 kèm toast MSG-52-08', () async {
      when(() => api.completeRegister(any())).thenAnswer((_) async => _success);

      final effect = await submit();

      expect(
        effect,
        isA<CredentialsRegistered>()
            .having((e) => e.path, 'path', Routes.app05ProfileSetup)
            .having((e) => e.toastMsgCode, 'toastMsgCode', MsgCode.MSG_52_08),
      );
      expect(tokens.access, 'access-1');
      expect(tokens.refresh, 'refresh-1');
      final request = verify(() => api.completeRegister(captureAny())).captured.single;
      expect(
        request,
        const CompleteRegisterRequest(
          verificationToken: _token,
          username: _username,
          password: _password,
          device: _device,
        ),
      );
      expect(state().isSubmitting, isFalse);
      expect(analytics.completeResults, ['success']);
    });

    test('BR-09 đang gửi thì bấm lần nữa không gửi trùng', () async {
      final pending = Completer<LoginResponse>();
      when(() => api.completeRegister(any())).thenAnswer((_) => pending.future);

      final first = submit();
      expect(state().isSubmitting, isTrue);
      expect(await submit(), isA<CredentialsNoEffect>());

      pending.complete(_success);
      expect(await first, isA<CredentialsRegistered>());
      expect(state().isSubmitting, isFalse);
      verify(() => api.completeRegister(any())).called(1);
    });

    test('AT-01 phiên đăng ký hết hạn: popup MSG-52-09, không lưu phiên', () async {
      when(() => api.completeRegister(any())).thenThrow(_server(MsgCode.MSG_52_09));

      final effect = await submit();

      expect(effect, isA<CredentialsSessionExpired>());
      expect(tokens.access, isNull);
      expect(state().isSubmitting, isFalse);
      expect(analytics.completeResults, ['session_expired']);
    });

    test('E8 email vừa được dùng cho tài khoản khác: popup MSG-49-06', () async {
      when(() => api.completeRegister(any())).thenThrow(_server(MsgCode.MSG_49_06));

      final effect = await submit();

      expect(effect, isA<CredentialsEmailExists>());
      expect(tokens.access, isNull);
      expect(analytics.completeResults, ['email_exists']);
    });

    test('E4 máy chủ báo mật khẩu chưa đạt: MSG-52-05 dưới ô Mật khẩu', () async {
      when(() => api.completeRegister(any())).thenThrow(_server(MsgCode.MSG_52_05));

      final effect = await submit();

      expect(
        effect,
        isA<CredentialsFieldError>().having((e) => e.field, 'field', CredentialsField.password),
      );
      expect(state().passwordError, _msg5205);
      expect(analytics.completeResults, ['validation_error']);
    });

    for (final (code, params, message) in [
      (
        MsgCode.MSG_52_01,
        {'tên đăng nhập / mật khẩu / xác nhận mật khẩu': 'tên đăng nhập'},
        _msg5201Username,
      ),
      (MsgCode.MSG_52_02, const <String, dynamic>{}, _msg5202),
      (
        MsgCode.MSG_52_04,
        const <String, dynamic>{},
        'Tên này được GoTogether dành riêng. Bạn chọn tên khác nhé.',
      ),
    ]) {
      test('V-03 máy chủ báo $code: hiện dưới ô Tên đăng nhập, không kèm gợi ý', () async {
        when(() => api.completeRegister(any())).thenThrow(_server(code, params));

        final effect = await submit();

        expect(
          effect,
          isA<CredentialsFieldError>().having((e) => e.field, 'field', CredentialsField.username),
        );
        expect(state().usernameError, message);
        expect(state().suggestions, isEmpty);
        expect(analytics.completeResults, ['validation_error']);
      });
    }

    test('AT-03 tên đã có người dùng: MSG-52-03 kèm 2 tên gợi ý, bấm một tên thì ẩn lỗi', () async {
      when(() => api.completeRegister(any()))
          .thenThrow(_server(MsgCode.MSG_52_03, {'gợi ý 1': 'minhanh1', 'gợi ý 2': 'minhanh_2'}));

      final effect = await submit();

      expect(
        effect,
        isA<CredentialsFieldError>().having((e) => e.field, 'field', CredentialsField.username),
      );
      expect(state().usernameError, 'Tên đã có người dùng. Thử: minhanh1, minhanh_2.');
      expect(state().suggestions, ['minhanh1', 'minhanh_2']);
      expect(analytics.paramsOf('register_username_taken'), [
        {'suggestionSelected': false},
      ]);

      final picked = controller().pickSuggestion('minhanh_2');

      expect(picked, 'minhanh_2');
      expect(state().usernameError, isNull);
      expect(state().suggestions, isEmpty);
      expect(analytics.paramsOf('register_username_taken').last, {'suggestionSelected': true});
    });

    test('A1 máy chủ chỉ gợi ý 1 tên: MSG-52-03 không còn chỗ trống chưa điền', () async {
      when(() => api.completeRegister(any()))
          .thenThrow(_server(MsgCode.MSG_52_03, {'gợi ý 1': 'minhanh1'}));

      await submit();

      expect(state().usernameError, 'Tên đã có người dùng. Thử: minhanh1.');
      expect(state().suggestions, ['minhanh1']);
    });

    test('V-03 bấm lại với đúng tên máy chủ vừa từ chối: giữ lỗi, không gửi lại', () async {
      when(() => api.completeRegister(any())).thenThrow(_server(MsgCode.MSG_52_04));
      await submit();

      final effect = await submit();

      expect(
        effect,
        isA<CredentialsFieldError>().having((e) => e.field, 'field', CredentialsField.username),
      );
      verify(() => api.completeRegister(any())).called(1);
    });

    test(
      'E9 máy chủ báo thành công nhưng thiếu token: banner máy chủ lỗi, không lưu phiên',
      () async {
        when(() => api.completeRegister(any()))
            .thenAnswer((_) async => const LoginResponse(result: LoginResult.success));

        final effect = await submit();

        expect(effect, isA<CredentialsNoEffect>());
        expect(state().banner, ErrorBanner.server);
        expect(state().isSubmitting, isFalse);
        expect(tokens.access, isNull);
        expect(analytics.completeResults, ['server_error']);
      },
    );

    test('E3 tên trùng nhưng máy chủ không kịp gợi ý: MSG-52-03 bỏ cụm "Thử: …"', () async {
      when(() => api.completeRegister(any())).thenThrow(_server(MsgCode.MSG_52_03));

      await submit();

      expect(state().usernameError, 'Tên đã có người dùng.');
      expect(state().suggestions, isEmpty);
    });

    test('E3 gợi ý rỗng được bỏ qua như không có gợi ý', () async {
      when(() => api.completeRegister(any()))
          .thenThrow(_server(MsgCode.MSG_52_03, {'gợi ý 1': '', 'gợi ý 2': ''}));

      await submit();

      expect(state().usernameError, 'Tên đã có người dùng.');
      expect(state().suggestions, isEmpty);
    });

    test('E9 mất mạng: banner MSG-47-01, giữ nguyên nội dung đã nhập', () async {
      when(() => api.completeRegister(any()))
          .thenThrow(const AppFailure(kind: FailureKind.network));

      final effect = await submit();

      expect(effect, isA<CredentialsNoEffect>());
      expect(state().banner, ErrorBanner.network);
      expect(state().usernameError, isNull);
      expect(state().passwordError, isNull);
      expect(state().isSubmitting, isFalse);
      expect(analytics.completeResults, ['network_error']);
    });

    test('E9 máy chủ lỗi: banner MSG-47-08', () async {
      when(() => api.completeRegister(any()))
          .thenThrow(const AppFailure(kind: FailureKind.server, statusCode: 500));

      final effect = await submit();

      expect(effect, isA<CredentialsNoEffect>());
      expect(state().banner, ErrorBanner.server);
      expect(analytics.completeResults, ['server_error']);
    });

    test('E9 gửi lại sau lỗi thì ẩn banner; đóng banner được', () async {
      when(() => api.completeRegister(any()))
          .thenThrow(const AppFailure(kind: FailureKind.network));
      await submit();
      expect(state().banner, ErrorBanner.network);

      when(() => api.completeRegister(any())).thenAnswer((_) async => _success);
      await submit();
      expect(state().banner, isNull);

      when(() => api.completeRegister(any())).thenThrow(const AppFailure(kind: FailureKind.server));
      await submit();
      expect(state().banner, ErrorBanner.server);
    });
  });

  group('A2 Thoát', () {
    test('AT-02 chọn "Thoát" thì gửi yêu cầu hủy phiên đăng ký', () async {
      when(() => api.cancelRegister(any())).thenAnswer((_) async {});

      controller().cancelSession(_token);
      await pumpEventQueue();

      final request = verify(() => api.cancelRegister(captureAny())).captured.single;
      expect(request, const CancelRegisterRequest(verificationToken: _token));
    });

    test('A2 hủy phiên lỗi (mất mạng) thì bỏ qua, không ném lỗi', () async {
      when(() => api.cancelRegister(any())).thenThrow(const AppFailure(kind: FailureKind.network));

      expect(() => controller().cancelSession(_token), returnsNormally);
      await pumpEventQueue();

      verify(() => api.cancelRegister(any())).called(1);
    });

    test('A2 hủy phiên mà máy chủ trả lỗi bất đồng bộ thì bỏ qua', () async {
      when(() => api.cancelRegister(any()))
          .thenAnswer((_) => Future.error(_server(MsgCode.MSG_52_09)));

      controller().cancelSession(_token);
      await pumpEventQueue();

      verify(() => api.cancelRegister(any())).called(1);
    });
  });

  test('Mục 13 sự kiện register_cred_view khi mở màn hình', () {
    controller().trackView();

    expect(analytics.events.single.$1, 'register_cred_view');
  });
}
