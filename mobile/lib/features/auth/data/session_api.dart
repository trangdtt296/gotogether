import 'package:dio/dio.dart';
import 'package:gotogether/core/network/api_client.dart';
import 'package:gotogether/features/auth/domain/session_models.dart';
import 'package:retrofit/retrofit.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'session_api.g.dart';

/// Kiểm tra phiên khi vào app (contracts/openapi, tag "App – Phiên đăng nhập").
@RestApi()
abstract class SessionApi {
  factory SessionApi(Dio dio, {String? baseUrl}) = _SessionApi;

  @GET('/app/auth/session')
  Future<SessionStatus> getStatus();

  /// A8: đồng ý điều khoản mới.
  @POST('/app/auth/consents')
  Future<void> reconsent(@Body() Map<String, dynamic> body);

  @POST('/app/auth/logout')
  Future<void> logout();
}

@Riverpod(keepAlive: true)
SessionApi sessionApi(Ref ref) => SessionApi(ref.watch(dioProvider));
