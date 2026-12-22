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

    /// APP-22 BR-09: số tem tối thiểu để mở Poster mùa của tôi.
    @Default(2) int posterMinStamps,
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

/// APP-23: chi tiết một con tem.
@freezed
abstract class StampDetail with _$StampDetail {
  const factory StampDetail({
    required int missionId,
    required PassportDifficulty difficulty,
    required int points,
    required int weekNo,
    required String missionTitle,
    required String cityName,
    required DateTime completedAt,
    required String groupName,

    /// A4: đã rời nhóm (MSG-23-04).
    required bool leftGroup,

    /// E2: ảnh bị ẩn do vi phạm.
    required bool photoHidden,
    String? place,

    /// AC-03: tem đạt trước / sau trong cùng cuốn hộ chiếu.
    int? prevMissionId,
    int? nextMissionId,
  }) = _StampDetail;

  factory StampDetail.fromJson(Map<String, dynamic> json) => _$StampDetailFromJson(json);
}

/// STT 6: "19:05, Thứ Bảy 21.11.2026" theo giờ trên máy.
String stampTimeLabel(DateTime date) {
  const weekdays = ['Thứ Hai', 'Thứ Ba', 'Thứ Tư', 'Thứ Năm', 'Thứ Sáu', 'Thứ Bảy', 'Chủ nhật'];
  final d = date.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(d.hour)}:${two(d.minute)}, ${weekdays[d.weekday - 1]} '
      '${two(d.day)}.${two(d.month)}.${d.year}';
}
