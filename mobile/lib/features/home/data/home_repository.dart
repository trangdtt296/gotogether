import 'package:gotogether/core/location/current_location.dart';
import 'package:gotogether/core/network/api_guard.dart';
import 'package:gotogether/core/storage/local_prefs_storage.dart';
import 'package:gotogether/features/home/data/home_api.dart';
import 'package:gotogether/features/home/domain/home_models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'home_repository.g.dart';

/// Nguồn dữ liệu Trang chủ APP-07: thành phố đã chọn lưu trên máy, vị trí hiện tại và API.
class HomeRepository {
  const HomeRepository(this._api, this._prefs, this._location);

  final HomeApi _api;
  final LocalPrefsStorage _prefs;
  final CurrentLocation _location;

  /// BR-01: đã tự chọn thì theo lựa chọn; chưa thì máy chủ chọn theo vị trí, rồi thành phố chính.
  Future<HomeData> load() async {
    final cityId = await _prefs.readHomeCityId();
    final position = await _location.read();
    final data = await guardApi(
      () => _api.getHome(
        cityId: cityId,
        latitude: position?.latitude,
        longitude: position?.longitude,
      ),
    );
    return data.copyWith(clockOffset: data.serverTime.difference(DateTime.now()));
  }

  /// APP-08: danh sách thành phố; gửi vị trí thì máy chủ trả thêm thành phố đang đứng.
  Future<HomeCityList> cities({double? latitude, double? longitude}) =>
      guardApi(() => _api.getCities(latitude: latitude, longitude: longitude));

  /// AC-04, AC-08: lưu thành phố người dùng tự chọn; nhóm đang chọn theo thành phố (BR-04).
  Future<void> chooseCity(int cityId) => _prefs.saveHomeCityId(cityId);
}

@Riverpod(keepAlive: true)
HomeRepository homeRepository(Ref ref) => HomeRepository(
  ref.watch(homeApiProvider),
  ref.watch(localPrefsStorageProvider),
  ref.watch(currentLocationProvider),
);
