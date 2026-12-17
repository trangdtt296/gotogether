/// Dữ liệu APP-24 (docs/srs/APP-24.md).
library;

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gotogether/features/passport/domain/passport_models.dart';

part 'album_models.freezed.dart';
part 'album_models.g.dart';

@freezed
abstract class AlbumData with _$AlbumData {
  const factory AlbumData({
    required int groupId,
    required String groupName,

    /// A1: mùa nhóm đã có ảnh, cộng mùa đang diễn ra; mới nhất đứng đầu.
    required List<AlbumOption> seasons,

    /// BR-01: không tính ảnh bị ẩn.
    required int photoCount,

    /// Mới nhất đứng đầu.
    required List<AlbumWeek> weeks,
    int? seasonId,
  }) = _AlbumData;

  factory AlbumData.fromJson(Map<String, dynamic> json) => _$AlbumDataFromJson(json);
}

@freezed
abstract class AlbumOption with _$AlbumOption {
  const factory AlbumOption({required int id, required String name}) = _AlbumOption;

  factory AlbumOption.fromJson(Map<String, dynamic> json) => _$AlbumOptionFromJson(json);
}

@freezed
abstract class AlbumWeek with _$AlbumWeek {
  const factory AlbumWeek({required int weekNo, required List<AlbumPhoto> photos}) = _AlbumWeek;

  factory AlbumWeek.fromJson(Map<String, dynamic> json) => _$AlbumWeekFromJson(json);
}

@freezed
abstract class AlbumPhoto with _$AlbumPhoto {
  const factory AlbumPhoto({
    required int completionId,
    required int missionId,
    required PassportDifficulty difficulty,
    required DateTime completedAt,

    /// Người xem có tem của nhiệm vụ này nên mở được APP-23 (AC-01).
    required bool hasStamp,
  }) = _AlbumPhoto;

  factory AlbumPhoto.fromJson(Map<String, dynamic> json) => _$AlbumPhotoFromJson(json);
}
