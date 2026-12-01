import 'package:dio/dio.dart';
import 'package:gotogether/app/env/app_env.dart';
import 'package:gotogether/core/network/auth_interceptor.dart';
import 'package:gotogether/core/storage/token_storage.dart';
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
      receiveTimeout: const Duration(seconds: 20),
      headers: {'Accept': 'application/json', 'Accept-Language': 'vi'},
    ),
  );
  dio.interceptors.add(AuthInterceptor(ref.watch(tokenStorageProvider), dio));
  if (env.isDev) {
    dio.interceptors.add(LogInterceptor(requestBody: true, responseBody: true));
  }
  return dio;
}
