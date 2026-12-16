import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/auth/session_repository.dart';
import 'package:gotogether/core/network/api_guard.dart';
import 'package:gotogether/core/state/viewed_city.dart';
import 'package:gotogether/features/leaderboard/data/leaderboard_api.dart';
import 'package:gotogether/features/leaderboard/domain/leaderboard_models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app27_leaderboard_controller.g.dart';

/// A1: thành phố, mùa đang chọn; giữ khi đổi tab. null = thành phố đang xem ở APP-07, mùa hiện
/// tại.
@Riverpod(keepAlive: true)
class LeaderboardSelection extends _$LeaderboardSelection {
  @override
  ({int? cityId, int? seasonId}) build() {
    ref
      ..watch(sessionStartedProvider)
      ..watch(sessionExpiryProvider);
    return (cityId: null, seasonId: null);
  }

  void showCity(int cityId) => state = (cityId: cityId, seasonId: null);

  void showSeason(int cityId, int seasonId) => state = (cityId: cityId, seasonId: seasonId);
}

/// APP-27: mỗi lần mở tab lấy lại từ máy chủ (BR-07, QĐ-15).
@riverpod
Future<LeaderboardData> app27Leaderboard(Ref ref) async {
  final selection = ref.watch(leaderboardSelectionProvider);
  final data = await guardApi(
    () => ref
        .watch(leaderboardApiProvider)
        .getLeaderboard(
          cityId: selection.cityId ?? ref.read(viewedCityProvider),
          seasonId: selection.seasonId,
        ),
  );
  ref.read(analyticsTrackerProvider).track('leaderboard_view', {
    'cityId': data.cityId,
    'seasonId': data.seasonId,
  });
  return data;
}
