/// Dữ liệu APP-26 (docs/srs/APP-26.md).
library;

import 'package:freezed_annotation/freezed_annotation.dart';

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
  }) = _CollectionData;

  factory CollectionData.fromJson(Map<String, dynamic> json) => _$CollectionDataFromJson(json);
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
  }) = _CollectionBadge;

  factory CollectionBadge.fromJson(Map<String, dynamic> json) => _$CollectionBadgeFromJson(json);
}
