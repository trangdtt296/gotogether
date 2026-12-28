/// Dữ liệu APP-22 (docs/srs/APP-22.md).
library;

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gotogether/core/time/vn_time.dart';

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

/// Hình ở giữa con tem do admin chọn cho nhiệm vụ (ADM-04 BR-09, ADM-20 BR-06).
@freezed
abstract class StampIcon with _$StampIcon {
  const factory StampIcon({
    /// Khóa hình có sẵn trong app.
    required String key,

    /// Hình admin tải lên: PNG một màu, nền trong suốt.
    String? imageUrl,
  }) = _StampIcon;

  factory StampIcon.fromJson(Map<String, dynamic> json) => _$StampIconFromJson(json);
}

@freezed
abstract class PassportStamp with _$PassportStamp {
  const factory PassportStamp({
    required int missionId,
    required DateTime awardedAt,

    /// null: máy chủ bản cũ chưa trả tên.
    String? missionTitle,

    /// null: dùng hình theo độ khó.
    StampIcon? icon,
  }) = _PassportStamp;

  factory PassportStamp.fromJson(Map<String, dynamic> json) => _$PassportStampFromJson(json);
}

/// Thứ tự hiển thị: tuần này, các tuần đã qua (mới nhất trước), các tuần chưa tới (gần nhất trước).
({List<PassportWeek> now, List<PassportWeek> upcoming}) passportWeekOrder(
  List<PassportWeek> weeks,
) {
  final newestFirst = [...weeks]..sort((a, b) => b.weekNo.compareTo(a.weekNo));
  bool future(PassportWeek w) => w.status == PassportWeekStatus.future;
  return (
    now: newestFirst.where((w) => !future(w)).toList(),
    upcoming: newestFirst.reversed.where(future).toList(),
  );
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
    StampIcon? icon,
  }) = _StampDetail;

  factory StampDetail.fromJson(Map<String, dynamic> json) => _$StampDetailFromJson(json);
}

/// STT 6: "19:05, Thứ Bảy 21.11.2026" theo giờ trên máy.
String stampTimeLabel(DateTime date) {
  final d = date.toLocal();
  return '${formatHourMinute(d)}, ${weekdayLabel(d)} ${formatStampDate(d)}';
}
