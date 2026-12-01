import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/env/app_env.dart';
import '../storage/token_storage.dart';
import 'auth_interceptor.dart';

/// Dio dùng chung cho mọi feature. Base URL lấy theo môi trường.
final dioProvider = Provider<Dio>((ref) {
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
});
