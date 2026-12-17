import 'package:dio/dio.dart';
import 'package:gotogether/core/network/api_client.dart';
import 'package:gotogether/features/passport/domain/collection_models.dart';
import 'package:retrofit/retrofit.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'collection_api.g.dart';

/// API Bộ sưu tập (contracts/openapi, tag "App – Hộ chiếu").
@RestApi()
abstract class CollectionApi {
  factory CollectionApi(Dio dio, {String? baseUrl}) = _CollectionApi;

  @GET('/app/me/collection')
  Future<CollectionData> getCollection();
}

@Riverpod(keepAlive: true)
CollectionApi collectionApi(Ref ref) => CollectionApi(ref.watch(dioProvider));
