import 'package:dio/dio.dart';
import 'package:gotogether/core/network/api_client.dart';
import 'package:gotogether/features/passport/domain/passport_models.dart';
import 'package:retrofit/retrofit.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'passport_api.g.dart';

/// API Hộ chiếu (contracts/openapi, tag "App – Hộ chiếu").
@RestApi()
abstract class PassportApi {
  factory PassportApi(Dio dio, {String? baseUrl}) = _PassportApi;

  @GET('/app/passport')
  Future<PassportData> getPassport({
    @Query('cityId') int? cityId,
    @Query('seasonId') int? seasonId,
  });
}

@Riverpod(keepAlive: true)
PassportApi passportApi(Ref ref) => PassportApi(ref.watch(dioProvider));
