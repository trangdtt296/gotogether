import 'package:dio/dio.dart';
import 'package:gotogether/core/network/api_client.dart';
import 'package:gotogether/features/leaderboard/domain/leaderboard_models.dart';
import 'package:retrofit/retrofit.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'leaderboard_api.g.dart';

/// API Xếp hạng (contracts/openapi, tag "App – Xếp hạng").
@RestApi()
abstract class LeaderboardApi {
  factory LeaderboardApi(Dio dio, {String? baseUrl}) = _LeaderboardApi;

  @GET('/app/leaderboard')
  Future<LeaderboardData> getLeaderboard({
    @Query('cityId') int? cityId,
    @Query('seasonId') int? seasonId,
  });

  @GET('/app/leaderboard/groups/{groupId}')
  Future<GroupRankData> getGroupRank(
    @Path('groupId') int groupId, {
    @Query('seasonId') int? seasonId,
  });
}

@Riverpod(keepAlive: true)
LeaderboardApi leaderboardApi(Ref ref) => LeaderboardApi(ref.watch(dioProvider));
