import 'package:dio/dio.dart';
import 'package:gotogether/app/env/app_env.dart';
import 'package:gotogether/core/auth/session_repository.dart';
import 'package:gotogether/core/network/auth_interceptor.dart';
import 'package:gotogether/core/network/safe_log_interceptor.dart';
import 'package:gotogether/core/network/system_block_interceptor.dart';
import 'package:gotogether/core/storage/token_storage.dart';
import 'package:gotogether/features/system_status/presentation/controllers/system_overlay_controller.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'api_client.g.dart';

/// Dio dùng chung cho mọi feature. Base URL lấy theo môi trường.
/// Client retrofit của từng feature nhận Dio này: `XxxApi(ref.watch(dioProvider))`.
@Riverpod(keepAlive: true)
Dio dio(Ref ref) {
  final env = ref.watch(appEnvProvider);
  final dio = Dio(
    BaseOptions(
      baseUrl: env.apiBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: env.apiTimeout,
      headers: {'Accept': 'application/json', 'Accept-Language': 'vi'},
    ),
  );
  // APP-47 BR-10: bảo trì / bắt buộc cập nhật đang hiện thì dừng mọi lệnh gọi khác ngoài cấu hình
  dio.interceptors.add(
    SystemBlockInterceptor(
      isBlocked: () => ref.read(systemOverlayControllerProvider.notifier).blocksApiCalls,
    ),
  );
  dio.interceptors.add(
    AuthInterceptor(
      ref.watch(tokenStorageProvider),
      dio,
      onSessionExpired: ({required accountLocked}) =>
          ref.read(sessionExpiryProvider.notifier).expired(accountLocked: accountLocked),
    ),
  );
  if (env.isDev) {
    // Không dùng LogInterceptor của Dio: ghi cả body đăng nhập (mật khẩu, OTP, token)
    dio.interceptors.add(SafeLogInterceptor());
  }
  return dio;
}
