import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/core/platform/client_platform.dart';
import 'package:gotogether/features/auth/domain/login_models.dart';
import 'package:gotogether/features/auth/domain/otp_models.dart';
import 'package:gotogether/features/auth/domain/register_models.dart';
import 'package:gotogether/features/auth/domain/social_provider.dart';
import 'package:gotogether/features/legal/domain/legal_document.dart';
import 'package:yaml/yaml.dart';

/// Model của app khai báo tay theo `contracts/openapi/gotogether-api.yaml` (docs/conventions/mobile.md).
/// Test này đọc contract và so tên trường JSON, giá trị enum của model với schema, để contract đổi
/// mà app chưa đổi thì CI báo (ci-mobile chạy khi `contracts/**` đổi).
///
/// - Request: mọi trường app gửi phải có trong schema; trường bắt buộc của schema app phải gửi.
/// - Response: mọi trường app đọc phải có trong schema (app được bỏ qua trường không dùng).
void main() {
  final doc =
      loadYaml(File('../contracts/openapi/gotogether-api.yaml').readAsStringSync()) as YamlMap;
  final schemas = (doc['components'] as YamlMap)['schemas'] as YamlMap;

  YamlMap schema(String name) {
    final s = schemas[name];
    if (s is! YamlMap) fail('Contract không có schema $name');
    return s;
  }

  /// Schema của một thuộc tính: theo `$ref`, `oneOf` / `anyOf` bỏ nhánh `type: null`.
  YamlMap? resolve(Object? node) {
    if (node is! YamlMap) return null;
    final ref = node[r'$ref'];
    if (ref is String) return schema(ref.split('/').last);
    for (final key in ['oneOf', 'anyOf']) {
      final branches = node[key];
      if (branches is YamlList) {
        for (final b in branches) {
          final r = resolve(b);
          if (r != null && r['type'] != 'null') return r;
        }
      }
    }
    return node;
  }

  Map<String, dynamic> json(Object model) => jsonDecode(jsonEncode(model)) as Map<String, dynamic>;

  /// So [data] (JSON của model) với schema [s]; [path] để báo lỗi dễ đọc.
  void check(Map<String, dynamic> data, YamlMap s, String path, {required bool request}) {
    final props = (s['properties'] as YamlMap?) ?? YamlMap();
    final unknown = data.keys.where((k) => !props.containsKey(k)).toList();
    expect(unknown, isEmpty, reason: '$path: trường không có trong contract');
    if (request) {
      final required = ((s['required'] as YamlList?) ?? YamlList()).cast<String>();
      final missing = required.where((k) => !data.containsKey(k)).toList();
      expect(missing, isEmpty, reason: '$path: thiếu trường bắt buộc của contract');
    }
    data.forEach((key, value) {
      final prop = resolve(props[key]);
      if (prop == null || value == null) return;
      final values = prop['enum'];
      if (values is YamlList && value is String) {
        expect(values, contains(value), reason: '$path.$key: giá trị enum không có trong contract');
      }
      if (value is Map<String, dynamic>) check(value, prop, '$path.$key', request: request);
      final item = resolve(prop['items']);
      if (value is List && item != null) {
        for (final v in value.whereType<Map<String, dynamic>>()) {
          check(v, item, '$path.$key[]', request: request);
        }
      }
    });
  }

  const device = LoginDevice(deviceId: 'd', deviceName: 'n', platform: ClientPlatform.android);
  final now = DateTime.utc(2026, 12);
  final otpSent = OtpSent(
    email: 'a@b.vn',
    codeSentAt: now,
    codeExpiresAt: now,
    resendAvailableAt: now,
  );

  group('Request khớp contract', () {
    final requests = <String, Object>{
      'PasswordLoginRequest': const PasswordLoginRequest(
        identifier: 'a',
        password: 'p',
        device: device,
        attestationToken: 't',
      ),
      'SocialLoginRequest': const SocialLoginRequest(
        provider: SocialProvider.google,
        idToken: 'i',
        device: device,
        consentDocumentIds: [1],
      ),
      'RegisterEmailRequest': const RegisterEmailRequest(
        email: 'a@b.vn',
        acceptTerms: true,
        acceptSensitiveData: true,
        device: device,
      ),
      'CompleteRegisterRequest': const CompleteRegisterRequest(
        verificationToken: 'v',
        username: 'u',
        password: 'p',
        device: device,
      ),
      'CancelRegisterRequest': const CancelRegisterRequest(verificationToken: 'v'),
      'VerifyOtpRequest': const VerifyOtpRequest(
        email: 'a@b.vn',
        flow: OtpFlow.register,
        code: '1',
      ),
      'ResendOtpRequest': const ResendOtpRequest(
        email: 'a@b.vn',
        flow: OtpFlow.resetPassword,
        device: device,
      ),
    };
    for (final MapEntry(key: name, value: model) in requests.entries) {
      test(name, () => check(json(model), schema(name), name, request: true));
    }
  });

  group('Response khớp contract', () {
    final responses = <String, Object>{
      'LoginResponse': LoginResponse(
        result: LoginResult.success,
        tokens: const SessionTokens(accessToken: 'a', refreshToken: 'r'),
        purgeAfter: now,
        consentDocuments: [
          ConsentDocument(
            id: 1,
            type: LegalDocumentType.termsPrivacy,
            versionNo: 1,
            effectiveAt: now,
          ),
        ],
      ),
      'RegisterEmailResponse': otpSent,
      'ResendOtpResponse': otpSent,
      'VerifyOtpResponse': VerifyOtpResponse(
        flow: OtpFlow.register,
        verificationToken: 'v',
        expiresAt: now,
      ),
    };
    for (final MapEntry(key: name, value: model) in responses.entries) {
      test(name, () => check(json(model), schema(name), name, request: false));
    }
  });

  group('Enum khớp contract (đủ mọi giá trị)', () {
    Set<String> contractEnum(String schemaName, String prop) {
      final p = resolve((schema(schemaName)['properties'] as YamlMap)[prop])!;
      return (p['enum'] as YamlList).cast<String>().toSet();
    }

    Set<Object?> jsonValues<T>(List<T> values, Object Function(T) build, String key) =>
        values.map((v) => json(build(v))[key]).toSet();

    test('LoginResult', () {
      expect(
        jsonValues(LoginResult.values, (r) => LoginResponse(result: r), 'result'),
        contractEnum('LoginResponse', 'result'),
      );
    });

    test('ClientPlatform', () {
      expect(
        jsonValues(
          ClientPlatform.values,
          (p) => LoginDevice(deviceId: 'd', deviceName: 'n', platform: p),
          'platform',
        ),
        contractEnum('LoginDevice', 'platform'),
      );
    });

    test('SocialProvider', () {
      expect(
        jsonValues(
          SocialProvider.values,
          (p) => SocialLoginRequest(provider: p, idToken: 'i', device: device),
          'provider',
        ),
        contractEnum('SocialLoginRequest', 'provider'),
      );
    });

    test('LegalDocumentType', () {
      expect(
        jsonValues(
          LegalDocumentType.values,
          (t) => ConsentDocument(id: 1, type: t, versionNo: 1, effectiveAt: now),
          'type',
        ),
        contractEnum('ConsentDocument', 'type'),
      );
    });

    test('OtpFlow', () {
      expect(
        jsonValues(OtpFlow.values, (f) => VerifyOtpRequest(email: 'e', flow: f, code: '1'), 'flow'),
        (schema('OtpFlow')['enum'] as YamlList).cast<String>().toSet(),
      );
    });
  });
}
