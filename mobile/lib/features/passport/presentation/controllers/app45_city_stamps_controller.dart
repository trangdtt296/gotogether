import 'package:gotogether/core/network/api_guard.dart';
import 'package:gotogether/features/passport/data/collection_api.dart';
import 'package:gotogether/features/passport/domain/collection_models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app45_city_stamps_controller.g.dart';

/// Mùa đang chọn ở APP-45; null = mùa hiện tại (máy chủ quyết định).
@riverpod
class CitySeasonSelection extends _$CitySeasonSelection {
  @override
  int? build(int cityId) => null;

  /// A1, AC-01
  // ignore: use_setters_to_change_properties
  void show(int seasonId) => state = seasonId;
}

/// APP-45: mỗi lần mở lấy lại từ máy chủ (QĐ-15).
@riverpod
Future<CityStampsData> app45CityStamps(Ref ref, int cityId) {
  final seasonId = ref.watch(citySeasonSelectionProvider(cityId));
  return guardApi(() => ref.watch(collectionApiProvider).getCityStamps(cityId, seasonId: seasonId));
}
