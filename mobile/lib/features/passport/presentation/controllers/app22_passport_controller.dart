import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/auth/session_repository.dart';
import 'package:gotogether/core/network/api_guard.dart';
import 'package:gotogether/core/state/viewed_city.dart';
import 'package:gotogether/features/passport/data/passport_api.dart';
import 'package:gotogether/features/passport/domain/passport_models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app22_passport_controller.g.dart';

/// Thành phố và mùa đang chọn ở hộ chiếu; giữ khi đổi tab. null = thành phố đang xem ở APP-07,
/// mùa đang diễn ra (luồng chính bước 1).
@Riverpod(keepAlive: true)
class PassportSelection extends _$PassportSelection {
  @override
  ({int? cityId, int? seasonId}) build() {
    ref
      ..watch(sessionStartedProvider)
      ..watch(sessionExpiryProvider);
    return (cityId: null, seasonId: null);
  }

  /// A1; mở từ APP-15, APP-20 thì là thành phố của nhóm đó.
  void showCity(int cityId) => state = (cityId: cityId, seasonId: null);

  /// A2
  void showSeason(int cityId, int seasonId) => state = (cityId: cityId, seasonId: seasonId);
}

/// APP-22: mỗi lần mở tab lấy lại từ máy chủ (QĐ-15).
@riverpod
Future<PassportData> app22Passport(Ref ref) {
  final selection = ref.watch(passportSelectionProvider);
  return _load(
    ref,
    cityId: selection.cityId ?? ref.read(viewedCityProvider),
    seasonId: selection.seasonId,
  );
}

/// Mở từ APP-15: thành phố của nhóm, mùa đang diễn ra; không đụng tới lựa chọn ở tab.
@riverpod
Future<PassportData> cityPassport(Ref ref, int cityId) => _load(ref, cityId: cityId);

Future<PassportData> _load(Ref ref, {int? cityId, int? seasonId}) async {
  final data = await guardApi(
    () => ref.watch(passportApiProvider).getPassport(cityId: cityId, seasonId: seasonId),
  );
  ref.read(analyticsTrackerProvider).track('passport_view', {
    'cityId': data.cityId,
    'seasonId': data.seasonId,
    'stampCount': data.stampCount,
  });
  return data;
}
