/// Dữ liệu APP-26 (docs/srs/APP-26.md).
library;

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gotogether/features/passport/domain/passport_models.dart';

part 'collection_models.freezed.dart';
part 'collection_models.g.dart';

@freezed
abstract class CollectionData with _$CollectionData {
  const factory CollectionData({
    required int stampCount,
    required int rareStampCount,
    required int cityCount,
    required int approvedProposalCount,

    /// Nhiều tem nhất đứng đầu (BR-04).
    required List<CollectionCity> cities,

    /// Chỉ huy hiệu đang bật, theo thứ tự cấu hình.
    required List<CollectionBadge> badges,

    /// STT 5: thành phố đủ số tem tối thiểu để mở Poster mùa của tôi.
    @Default(<CollectionPosterCity>[]) List<CollectionPosterCity> posterCities,
  }) = _CollectionData;

  factory CollectionData.fromJson(Map<String, dynamic> json) => _$CollectionDataFromJson(json);
}

@freezed
abstract class CollectionPosterCity with _$CollectionPosterCity {
  const factory CollectionPosterCity({
    required int cityId,
    required String name,
    required int seasonId,
  }) = _CollectionPosterCity;

  factory CollectionPosterCity.fromJson(Map<String, dynamic> json) =>
      _$CollectionPosterCityFromJson(json);
}

@freezed
abstract class CollectionCity with _$CollectionCity {
  const factory CollectionCity({
    required int cityId,
    required String name,
    required int stampCount,

    /// Thành phố nhiều tem nhất là 100.
    required int percent,
  }) = _CollectionCity;

  factory CollectionCity.fromJson(Map<String, dynamic> json) => _$CollectionCityFromJson(json);
}

@freezed
abstract class CollectionBadge with _$CollectionBadge {
  const factory CollectionBadge({
    /// Mã ổn định để chọn biểu tượng, vd FIRST_TRIP.
    required String code,
    required String name,
    required String description,
    required bool earned,
    required int progress,
    required int target,

    /// Chỉ có khi đã đạt (A1).
    DateTime? awardedAt,

    /// Hình admin chọn (ADM-20 BR-09); null: dùng biểu tượng theo [code].
    StampIcon? icon,
  }) = _CollectionBadge;

  factory CollectionBadge.fromJson(Map<String, dynamic> json) => _$CollectionBadgeFromJson(json);
}

/// APP-45: tem của một thành phố qua mọi mùa (docs/srs/APP-45.md).
@freezed
abstract class CityStampsData with _$CityStampsData {
  const factory CityStampsData({
    required int cityId,
    required String cityName,

    /// Tổng tem và số mùa đã có tem, tính mọi mùa (STT 1).
    required int stampCount,
    required int seasonCount,

    /// Mùa đã có tem cộng mùa đang diễn ra, mới nhất đứng đầu.
    required List<CityStampSeason> seasons,

    /// Các tuần đã bắt đầu của mùa đang xem, mới nhất đứng đầu.
    required List<CityStampWeek> weeks,
    int? seasonId,
  }) = _CityStampsData;

  factory CityStampsData.fromJson(Map<String, dynamic> json) => _$CityStampsDataFromJson(json);
}

@freezed
abstract class CityStampSeason with _$CityStampSeason {
  const factory CityStampSeason({required int id, required String name}) = _CityStampSeason;

  factory CityStampSeason.fromJson(Map<String, dynamic> json) => _$CityStampSeasonFromJson(json);
}

@freezed
abstract class CityStampWeek with _$CityStampWeek {
  const factory CityStampWeek({required int weekNo, required List<CityStampSlot> slots}) =
      _CityStampWeek;

  factory CityStampWeek.fromJson(Map<String, dynamic> json) => _$CityStampWeekFromJson(json);
}

@freezed
abstract class CityStampSlot with _$CityStampSlot {
  const factory CityStampSlot({
    required PassportDifficulty difficulty,

    /// null: ô chưa có tem.
    int? missionId,
    StampIcon? icon,
  }) = _CityStampSlot;

  factory CityStampSlot.fromJson(Map<String, dynamic> json) => _$CityStampSlotFromJson(json);
}
