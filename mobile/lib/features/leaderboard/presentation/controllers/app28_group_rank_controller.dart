import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/network/api_guard.dart';
import 'package:gotogether/features/leaderboard/data/leaderboard_api.dart';
import 'package:gotogether/features/leaderboard/domain/leaderboard_models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app28_group_rank_controller.g.dart';

/// APP-28: mỗi lần mở lấy lại từ máy chủ (QĐ-15).
@riverpod
Future<GroupRankData> app28GroupRank(Ref ref, int groupId, int? seasonId) async {
  final data = await guardApi(
    () => ref.watch(leaderboardApiProvider).getGroupRank(groupId, seasonId: seasonId),
  );
  // Mục 11: rank_detail_view
  ref.read(analyticsTrackerProvider).track('rank_detail_view', {'mine': data.mine});
  return data;
}
