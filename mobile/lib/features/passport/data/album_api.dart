import 'package:dio/dio.dart';
import 'package:gotogether/core/network/api_client.dart';
import 'package:gotogether/features/passport/domain/album_models.dart';
import 'package:retrofit/retrofit.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'album_api.g.dart';

/// API Album ảnh nhóm (contracts/openapi, tag "App – Hộ chiếu").
@RestApi()
abstract class AlbumApi {
  factory AlbumApi(Dio dio, {String? baseUrl}) = _AlbumApi;

  @GET('/app/groups/{groupId}/album')
  Future<AlbumData> getAlbum(@Path('groupId') int groupId, {@Query('seasonId') int? seasonId});

  /// Ảnh riêng tư: phải gửi kèm phiên đăng nhập. [thumb] true: ảnh thu nhỏ cho lưới.
  @GET('/app/groups/{groupId}/album/photos/{completionId}')
  @DioResponseType(ResponseType.bytes)
  Future<List<int>> getPhoto(
    @Path('groupId') int groupId,
    @Path('completionId') int completionId, {
    @Query('thumb') bool thumb = false,
  });
}

@Riverpod(keepAlive: true)
AlbumApi albumApi(Ref ref) => AlbumApi(ref.watch(dioProvider));
