import 'package:dio/dio.dart';
import 'package:gotogether/core/network/api_client.dart';
import 'package:gotogether/features/checkins/domain/checkin_models.dart';
import 'package:retrofit/retrofit.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'checkins_api.g.dart';

/// API check-in (contracts/openapi, tag "App – Check-in").
@RestApi()
abstract class CheckinsApi {
  factory CheckinsApi(Dio dio, {String? baseUrl}) = _CheckinsApi;

  @POST('/app/missions/{missionId}/checkin')
  Future<CheckinResult> checkin(
    @Path('missionId') int missionId,
    @Body() Map<String, dynamic> body,
  );
}

@Riverpod(keepAlive: true)
CheckinsApi checkinsApi(Ref ref) => CheckinsApi(ref.watch(dioProvider));
