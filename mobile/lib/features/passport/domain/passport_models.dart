/// Dữ liệu APP-22 (docs/srs/APP-22.md).
library;

import 'package:freezed_annotation/freezed_annotation.dart';

part 'passport_models.freezed.dart';
part 'passport_models.g.dart';

@freezed
abstract class PassportData with _$PassportData {
  const factory PassportData({
    required String displayName,
    required int cityId,

    /// A1: đủ các thành phố đang hoạt động.
    required List<PassportOption> cities,

    /// A2: mùa đã có tem ở thành phố này, cộng mùa đang diễn ra.
    required List<PassportOption> seasons,
    required int weekCount,
    required int stampCount,
    required bool hasGroup,

    /// Mới nhất đứng đầu.
    required List<PassportWeek> weeks,
    int? seasonId,
    int? currentWeekNo,
  }) = _PassportData;

  factory PassportData.fromJson(Map<String, dynamic> json) => _$PassportDataFromJson(json);
}

@freezed
abstract class PassportOption with _$PassportOption {
  const factory PassportOption({required int id, required String name}) = _PassportOption;

  factory PassportOption.fromJson(Map<String, dynamic> json) => _$PassportOptionFromJson(json);
}

enum PassportWeekStatus {
  @JsonValue('PAST')
  past,
  @JsonValue('CURRENT')
  current,
  @JsonValue('FUTURE')
  future,
}

@freezed
abstract class PassportWeek with _$PassportWeek {
  const factory PassportWeek({
    required int weekNo,
    required PassportWeekStatus status,
    required List<PassportSlot> slots,
  }) = _PassportWeek;

  factory PassportWeek.fromJson(Map<String, dynamic> json) => _$PassportWeekFromJson(json);
}

enum PassportDifficulty {
  @JsonValue('EASY')
  easy,
  @JsonValue('MEDIUM')
  medium,
  @JsonValue('HARD')
  hard,
}

@freezed
abstract class PassportSlot with _$PassportSlot {
  const factory PassportSlot({
    required PassportDifficulty difficulty,

    /// AC-04: nhiệm vụ của ô trống tuần này khi đang có nhóm ở thành phố.
    int? missionId,
    PassportStamp? stamp,
  }) = _PassportSlot;

  factory PassportSlot.fromJson(Map<String, dynamic> json) => _$PassportSlotFromJson(json);
}

@freezed
abstract class PassportStamp with _$PassportStamp {
  const factory PassportStamp({required int missionId, required DateTime awardedAt}) =
      _PassportStamp;

  factory PassportStamp.fromJson(Map<String, dynamic> json) => _$PassportStampFromJson(json);
}

/// BR-03: ô tem theo trạng thái.
enum PassportCell { stamped, open, missed, upcoming }

PassportCell passportCellOf(PassportWeekStatus week, PassportSlot slot) {
  if (slot.stamp != null) return PassportCell.stamped;
  return switch (week) {
    PassportWeekStatus.current => PassportCell.open,
    PassportWeekStatus.past => PassportCell.missed,
    PassportWeekStatus.future => PassportCell.upcoming,
  };
}
