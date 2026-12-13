import 'package:gotogether/core/location/current_location.dart';
import 'package:gotogether/core/permissions/app_permissions.dart';
import 'package:gotogether/features/home/data/home_repository.dart';
import 'package:gotogether/features/home/domain/home_models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app08_city_picker_controller.g.dart';

/// Vị trí của người dùng khi mở bảng chọn thành phố (APP-08).
sealed class CityPickerLocation {
  const CityPickerLocation();
}

/// V-01: chưa có quyền vị trí. [blocked]: đã từ chối, chỉ bật được trong Cài đặt.
class LocationNotAllowed extends CityPickerLocation {
  const LocationNotAllowed({required this.blocked});

  final bool blocked;
}

/// E1: có quyền nhưng không lấy được vị trí trong 5 giây.
class LocationUnavailable extends CityPickerLocation {
  const LocationUnavailable();
}

class LocationFound extends CityPickerLocation {
  const LocationFound(this.latitude, this.longitude);

  final double latitude;
  final double longitude;
}

@riverpod
Future<CityPickerLocation> app08Location(Ref ref) async {
  final permission = await ref.watch(appPermissionsProvider).read(AppPermission.location);
  // Vị trí gần đúng vẫn đủ để biết đang ở thành phố nào
  if (permission == AppPermissionState.notAsked || permission == AppPermissionState.denied) {
    return LocationNotAllowed(blocked: permission == AppPermissionState.denied);
  }
  final position = await ref
      .watch(currentLocationProvider)
      .read()
      .timeout(const Duration(seconds: 5), onTimeout: () => null);
  return position == null
      ? const LocationUnavailable()
      : LocationFound(position.latitude, position.longitude);
}

/// Danh sách tải ngay, không chờ vị trí; có vị trí thì gọi thêm để biết đang ở đâu. Không lưu trên
/// máy (QĐ-15).
@riverpod
Future<HomeCityList> app08Cities(Ref ref, {double? latitude, double? longitude}) =>
    ref.watch(homeRepositoryProvider).cities(latitude: latitude, longitude: longitude);
