import 'package:dio/dio.dart';
import 'package:gotogether/core/network/api_client.dart';
import 'package:gotogether/features/missions/domain/mission_models.dart';
import 'package:retrofit/retrofit.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'missions_api.g.dart';

/// API nhiệm vụ (contracts/openapi, tag "App – Nhiệm vụ").
@RestApi()
abstract class MissionsApi {
  factory MissionsApi(Dio dio, {String? baseUrl}) = _MissionsApi;

  @GET('/app/missions/{missionId}')
  Future<MissionDetail> getMission(@Path('missionId') int missionId);
}

@Riverpod(keepAlive: true)
MissionsApi missionsApi(Ref ref) => MissionsApi(ref.watch(dioProvider));
