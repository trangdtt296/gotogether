/// Dữ liệu APP-09 (mục 10 của docs/srs/APP-09.md). Không lưu trên máy (QĐ-15).
library;

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/passport/domain/passport_models.dart';

part 'mission_models.freezed.dart';
part 'mission_models.g.dart';

/// Trạng thái của nhóm với nhiệm vụ (BR-05), máy chủ quyết định.
enum MissionGroupStatus {
  @JsonValue('COMPLETED')
  completed,
  @JsonValue('EXPIRED')
  expired,
  @JsonValue('PENDING_APPROVAL')
  pendingApproval,
  @JsonValue('OTHER_CITY')
  otherCity,
  @JsonValue('NO_GROUP')
  noGroup,
  @JsonValue('NEED_MEMBERS')
  needMembers,
  @JsonValue('READY')
  ready,
}

GtDifficulty _difficulty(String value) => GtDifficulty.values.byName(value.toLowerCase());

/// Nhóm của người dùng ở thành phố của nhiệm vụ (BR-06).
@freezed
abstract class MissionGroup with _$MissionGroup {
  const factory MissionGroup({required int id, required String name}) = _MissionGroup;

  factory MissionGroup.fromJson(Map<String, dynamic> json) => _$MissionGroupFromJson(json);
}

/// Vùng thành phố của nhiệm vụ tự do.
@freezed
abstract class MissionArea with _$MissionArea {
  const factory MissionArea({
    required double minLat,
    required double minLng,
    required double maxLat,
    required double maxLng,
  }) = _MissionArea;

  factory MissionArea.fromJson(Map<String, dynamic> json) => _$MissionAreaFromJson(json);
}

@freezed
abstract class MissionDetail with _$MissionDetail {
  const factory MissionDetail({
    required int id,
    required int cityId,
    required String cityName,
    required String title,
    required String description,
    @JsonKey(fromJson: _difficulty) required GtDifficulty difficulty,
    required int points,

    /// BR-01: một điểm, hay tự do trong thành phố.
    required bool singlePoint,

    /// Hết hạn tuần nhiệm vụ (V-02, BR-08).
    required DateTime deadline,
    required MissionGroupStatus groupStatus,
    String? address,
    double? latitude,
    double? longitude,
    int? radiusM,
    MissionArea? area,

    /// BR-04: rỗng khi không phải đề xuất hoặc người đề xuất ẩn tên.
    String? proposerName,
    MissionGroup? group,
    String? otherGroupName,
    String? otherGroupCityName,
    DateTime? completedAt,

    /// Hình ở giữa con tem (APP-20 BR-01); null: dùng hình theo độ khó.
    StampIcon? stampIcon,
  }) = _MissionDetail;

  factory MissionDetail.fromJson(Map<String, dynamic> json) => _$MissionDetailFromJson(json);
}
