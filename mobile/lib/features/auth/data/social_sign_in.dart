import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:gotogether/app/env/app_env.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'social_sign_in.g.dart';

enum SocialProvider {
  google('GOOGLE', 'Google'),
  apple('APPLE', 'Apple');

  SocialProvider(this.apiValue, this.label);

  /// Giá trị `provider` gửi lên `/auth/login/social`.
  final String apiValue;

  /// Tên hiển thị (MSG-03-07 đổi "Google" thành "Apple", A9 bước 4).
  final String label;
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
  GoogleSocialSignIn(this.serverClientId);

  final String serverClientId;
  Future<void>? _initialized;

  @override
  Future<String?> signIn(SocialProvider provider) async {
    final google = GoogleSignIn.instance;
    try {
      await (_initialized ??= google.initialize(serverClientId: serverClientId));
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

/// Chọn cách đăng nhập theo nhà cung cấp: Google thật khi đã có Client ID; bản dev dùng token giả
/// cho phần chưa cấu hình (Apple, hoặc Google khi chưa điền GOOGLE_SERVER_CLIENT_ID).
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
  return ProviderSocialSignIn(
    google: env.googleServerClientId.isNotEmpty
        ? GoogleSocialSignIn(env.googleServerClientId)
        : fallback,
    // TODO(KAN-24): A9 dùng sign_in_with_apple khi có cấu hình Sign in with Apple
    apple: fallback,
  );
}
