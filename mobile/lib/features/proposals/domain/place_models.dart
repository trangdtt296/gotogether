/// Dữ liệu APP-30 (docs/srs/APP-30.md).
library;

import 'package:freezed_annotation/freezed_annotation.dart';

part 'place_models.freezed.dart';
part 'place_models.g.dart';

/// Vùng bản đồ của thành phố đã chọn ở APP-29.
@freezed
abstract class PlaceArea with _$PlaceArea {
  const factory PlaceArea({
    required int cityId,
    required String cityName,
    double? minLat,
    double? minLng,
    double? maxLat,
    double? maxLng,

    /// Trung tâm đô thị để mở bản đồ.
    double? centerLat,
    double? centerLng,
  }) = _PlaceArea;

  factory PlaceArea.fromJson(Map<String, dynamic> json) => _$PlaceAreaFromJson(json);
}

/// Một kết quả tìm kiếm; tọa độ null khi mới là gợi ý.
@freezed
abstract class Place with _$Place {
  const factory Place({
    required String id,
    required String name,
    required String address,
    double? latitude,
    double? longitude,
  }) = _Place;

  factory Place.fromJson(Map<String, dynamic> json) => _$PlaceFromJson(json);
}

@freezed
abstract class PlaceList with _$PlaceList {
  const factory PlaceList({required List<Place> places}) = _PlaceList;

  factory PlaceList.fromJson(Map<String, dynamic> json) => _$PlaceListFromJson(json);
}

/// Điểm dưới ghim.
@freezed
abstract class PlacePin with _$PlacePin {
  const factory PlacePin({required bool insideCity, String? name, String? address}) = _PlacePin;

  factory PlacePin.fromJson(Map<String, dynamic> json) => _$PlacePinFromJson(json);
}

/// Kết quả trả về APP-29: "Tự do trong thành phố" hoặc một địa điểm đã ghim.
@freezed
abstract class PlaceChoice with _$PlaceChoice {
  const PlaceChoice._();

  const factory PlaceChoice.free() = FreePlaceChoice;

  const factory PlaceChoice.pinned({
    required String name,
    required String address,
    required double latitude,
    required double longitude,
  }) = PinnedPlaceChoice;
}
