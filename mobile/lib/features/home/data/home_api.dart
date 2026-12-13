import 'package:dio/dio.dart';
import 'package:gotogether/core/network/api_client.dart';
import 'package:gotogether/features/home/domain/home_models.dart';
import 'package:retrofit/retrofit.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'home_api.g.dart';

/// API Trang chủ (contracts/openapi, tag "App – Trang chủ").
@RestApi()
abstract class HomeApi {
  factory HomeApi(Dio dio, {String? baseUrl}) = _HomeApi;

  @GET('/app/home/cities')
  Future<HomeCityList> getCities({
    @Query('latitude') double? latitude,
    @Query('longitude') double? longitude,
  });

  @GET('/app/home')
  Future<HomeData> getHome({
    @Query('cityId') int? cityId,
    @Query('latitude') double? latitude,
    @Query('longitude') double? longitude,
  });
}

@Riverpod(keepAlive: true)
HomeApi homeApi(Ref ref) => HomeApi(ref.watch(dioProvider));
