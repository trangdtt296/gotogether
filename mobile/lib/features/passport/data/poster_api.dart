import 'package:dio/dio.dart';
import 'package:gotogether/core/network/api_client.dart';
import 'package:gotogether/features/passport/domain/poster_models.dart';
import 'package:retrofit/retrofit.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'poster_api.g.dart';

/// API Poster cuối mùa (contracts/openapi, tag "App – Hộ chiếu").
@RestApi()
abstract class PosterApi {
  factory PosterApi(Dio dio, {String? baseUrl}) = _PosterApi;

  @GET('/app/poster')
  Future<PosterData> getPoster(@Query('cityId') int cityId, {@Query('seasonId') int? seasonId});

  /// BR-06: lưu cho riêng người dùng hiện tại; trả poster sau khi lưu.
  @PUT('/app/poster/settings')
  Future<PosterData> saveSetting(@Body() PosterSettingBody body);

  /// Ảnh riêng tư: phải gửi kèm phiên đăng nhập. [thumb] true: ảnh thu nhỏ cho lưới chọn ảnh.
  @GET('/app/poster/photos/{stampId}')
  @DioResponseType(ResponseType.bytes)
  Future<List<int>> getPhoto(@Path('stampId') int stampId, {@Query('thumb') bool thumb = false});
}

@Riverpod(keepAlive: true)
PosterApi posterApi(Ref ref) => PosterApi(ref.watch(dioProvider));
