import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:gotogether/app/env/app_env.dart';
import 'package:gotogether/features/auth/domain/social_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

export 'package:gotogether/features/auth/domain/social_provider.dart';

part 'social_sign_in.g.dart';

/// Apple ID token có dùng email ẩn (…@privaterelay.appleid.com) không, đọc claim `is_private_email`
/// (chỉ cho sự kiện `login_apple`, APP-03 mục 13; backend vẫn tự xác minh token). Token không phải
/// JWT (bản dev) hoặc không có claim thì trả `null`.
bool? appleUsesHiddenEmail(String idToken) {
  final parts = idToken.split('.');
  if (parts.length != 3) return null;
  try {
    final payload = jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))));
    if (payload is! Map<String, dynamic>) return null;
    return switch (payload['is_private_email']) {
      final bool v => v,
      final String v => v == 'true',
      _ => null,
    };
  } on FormatException {
    return null;
  }
}

/// Lỗi từ hộp đăng nhập Google / Apple của hệ thống (E7 → MSG-03-07).
class SocialSignInException implements Exception {
  const SocialSignInException(this.provider);

  final SocialProvider provider;
}

/// Mở hộp đăng nhập Google / Apple của hệ thống và lấy ID token (APP-03 A1, A9).
abstract interface class SocialSignIn {
  /// ID token; `null` khi người dùng đóng hộp chọn (ở lại APP-03, không báo lỗi).
  ///
  /// Ném [SocialSignInException] khi Google / Apple trả lỗi.
  Future<String?> signIn(SocialProvider provider);
}

/// Bản giả cho flavor dev: trả token dạng `dev:<sub>:<email>:<tên>` mà backend dev chấp nhận
/// (`app.auth.dev-stubs`). Lần đầu tạo tài khoản mới nên hiện bảng đồng ý điều khoản (A10).
class DevSocialSignIn implements SocialSignIn {
  const DevSocialSignIn();

  @override
  Future<String?> signIn(SocialProvider provider) async {
    final key = provider.name;
    return 'dev:dev-$key-user:dev.$key.user@gmail.com:Người dùng $key';
  }
}

/// Chưa có cấu hình (Client ID Google / Sign in with Apple): báo lỗi MSG-03-07.
class UnconfiguredSocialSignIn implements SocialSignIn {
  const UnconfiguredSocialSignIn();

  @override
  Future<String?> signIn(SocialProvider provider) async => throw SocialSignInException(provider);
}

/// Đăng nhập Google thật (A1): mở hộp chọn tài khoản Google của hệ thống, lấy ID token có
/// audience là Web client ID của GoTogether để backend xác minh.
class GoogleSocialSignIn implements SocialSignIn {
  GoogleSocialSignIn(this.serverClientId, {this.clientId});

  final String serverClientId;

  /// iOS client ID; Android không cần.
  final String? clientId;
  Future<void>? _initialized;

  @override
  Future<String?> signIn(SocialProvider provider) async {
    final google = GoogleSignIn.instance;
    try {
      await (_initialized ??= google.initialize(
        clientId: clientId,
        serverClientId: serverClientId,
      ));
      // Đăng xuất phiên Google cũ trong app để lần nào cũng được chọn tài khoản
      await google.signOut();
      final account = await google.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) throw SocialSignInException(provider);
      return idToken;
    } on GoogleSignInException catch (e) {
      // A1: người dùng đóng hộp chọn thì ở lại APP-03, không báo lỗi
      if (e.code == GoogleSignInExceptionCode.canceled) return null;
      // E7: MSG-03-07 (không ghi token vào log)
      debugPrint('[google_sign_in] ${e.code}: ${e.description}');
      throw SocialSignInException(provider);
    }
  }
}

/// Đăng nhập Apple thật (A9, QĐ-46, chỉ iOS): mở hộp Sign in with Apple của hệ thống, lấy ID token
/// có audience là Bundle ID của app để backend xác minh (`APPLE_CLIENT_IDS`). BR-14: chấp nhận cả
/// email ẩn …@privaterelay.appleid.com.
class AppleSocialSignIn implements SocialSignIn {
  const AppleSocialSignIn();

  @override
  Future<String?> signIn(SocialProvider provider) async {
    try {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: const [AppleIDAuthorizationScopes.email, AppleIDAuthorizationScopes.fullName],
      );
      final idToken = credential.identityToken;
      if (idToken == null || idToken.isEmpty) throw SocialSignInException(provider);
      return idToken;
    } on SignInWithAppleAuthorizationException catch (e) {
      // A9: người dùng đóng hộp đăng nhập thì ở lại APP-03, không báo lỗi
      if (e.code == AuthorizationErrorCode.canceled) return null;
      // E7: MSG-03-07 (không ghi token vào log)
      debugPrint('[sign_in_with_apple] ${e.code}: ${e.message}');
      throw SocialSignInException(provider);
    } on SignInWithAppleException catch (e) {
      debugPrint('[sign_in_with_apple] $e');
      throw SocialSignInException(provider);
    }
  }
}

/// Chọn cách đăng nhập theo nhà cung cấp: Google thật khi đã có Client ID; bản dev dùng token giả
/// cho phần chưa cấu hình (chưa điền GOOGLE_SERVER_CLIENT_ID / chưa bật APPLE_SIGN_IN_ENABLED).
class ProviderSocialSignIn implements SocialSignIn {
  const ProviderSocialSignIn({required this.google, required this.apple});

  final SocialSignIn google;
  final SocialSignIn apple;

  @override
  Future<String?> signIn(SocialProvider provider) => switch (provider) {
    SocialProvider.google => google.signIn(provider),
    SocialProvider.apple => apple.signIn(provider),
  };
}

@Riverpod(keepAlive: true)
SocialSignIn socialSignIn(Ref ref) {
  final env = ref.watch(appEnvProvider);
  final fallback = env.isDev ? const DevSocialSignIn() : const UnconfiguredSocialSignIn();
  // iOS cần thêm iOS client ID; gọi Google khi thiếu sẽ làm app văng
  final isIos = defaultTargetPlatform == TargetPlatform.iOS;
  final hasGoogle =
      env.googleServerClientId.isNotEmpty && (!isIos || env.googleIosClientId.isNotEmpty);
  return ProviderSocialSignIn(
    google: hasGoogle
        ? GoogleSocialSignIn(
            env.googleServerClientId,
            clientId: isIos ? env.googleIosClientId : null,
          )
        : fallback,
    apple: env.appleSignInEnabled ? const AppleSocialSignIn() : fallback,
  );
}
