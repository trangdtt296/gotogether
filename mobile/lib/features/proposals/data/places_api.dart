import 'package:dio/dio.dart';
import 'package:gotogether/core/network/api_client.dart';
import 'package:gotogether/features/proposals/domain/place_models.dart';
import 'package:retrofit/retrofit.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'places_api.g.dart';

/// API bản đồ cho đề xuất (contracts/openapi, tag "App – Đề xuất").
@RestApi()
abstract class PlacesApi {
  factory PlacesApi(Dio dio, {String? baseUrl}) = _PlacesApi;

  @GET('/app/places/area')
  Future<PlaceArea> getArea(@Query('cityId') int cityId);

  @GET('/app/places/search')
  Future<PlaceList> search(@Query('cityId') int cityId, @Query('q') String query);

  @GET('/app/places/detail')
  Future<Place> getDetail(@Query('id') String id);

  @GET('/app/places/pin')
  Future<PlacePin> getPin(
    @Query('cityId') int cityId,
    @Query('lat') double latitude,
    @Query('lng') double longitude,
  );
}

@Riverpod(keepAlive: true)
PlacesApi placesApi(Ref ref) => PlacesApi(ref.watch(dioProvider));
