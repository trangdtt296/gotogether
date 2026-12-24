/// Dữ liệu APP-25 (docs/srs/APP-25.md).
library;

import 'package:freezed_annotation/freezed_annotation.dart';

part 'poster_models.freezed.dart';
part 'poster_models.g.dart';

/// Màu chữ trên ảnh nền của mẫu (ADM-20): [dark] cho nền sáng, [light] cho nền tối.
enum PosterTextTone {
  @JsonValue('DARK')
  dark,
  @JsonValue('LIGHT')
  light,
}

/// Khổ poster (A1): 9:16 dùng 4 ảnh, 1:1 dùng 3 ảnh.
enum PosterAspect {
  @JsonValue('9x16')
  portrait(9, 16, 4, '9:16'),
  @JsonValue('1x1')
  square(1, 1, 3, '1:1');

  PosterAspect(this.w, this.h, this.photoCount, this.label);

  final int w;
  final int h;
  final int photoCount;
  final String label;

  /// Giá trị gửi lên máy chủ.
  String get wire => this == portrait ? '9x16' : '1x1';
}

@freezed
abstract class PosterData with _$PosterData {
  const factory PosterData({
    required int cityId,
    required String cityName,

    /// BR-02: mùa đã chốt thì ghi "Tổng kết mùa x", số liệu cố định.
    required bool finalized,
    required String displayName,
    required int stampCount,
    required int rareStampCount,

    /// BR-01: số tem tối thiểu để mở poster (ADM-22).
    required int minStamps,
    required bool unlocked,
    required PosterAspect aspect,

    /// BR-03: ảnh app tự chọn theo thứ tự trên poster, tối đa 4.
    required List<int> autoStampIds,

    /// BR-07: mọi ảnh kép còn quyền xem trong mùa.
    required List<PosterPhoto> photos,
    required List<PosterTemplate> templates,
    int? seasonId,
    String? seasonName,

    /// BR-04: nhóm đạt điểm cao nhất mà người dùng đã tham gia; null khi chưa có.
    PosterGroup? group,

    /// Ảnh người dùng tự chọn; null là dùng ảnh app tự chọn.
    List<int>? selectedStampIds,

    /// Mẫu đang dùng (A3), chỉ của người dùng này (BR-06).
    int? templateId,
  }) = _PosterData;

  factory PosterData.fromJson(Map<String, dynamic> json) => _$PosterDataFromJson(json);
}

@freezed
abstract class PosterGroup with _$PosterGroup {
  const factory PosterGroup({required String name, required int rank}) = _PosterGroup;

  factory PosterGroup.fromJson(Map<String, dynamic> json) => _$PosterGroupFromJson(json);
}

@freezed
abstract class PosterPhoto with _$PosterPhoto {
  const factory PosterPhoto({
    required int stampId,
    required int missionId,
    required String difficulty,
    required int weekNo,
  }) = _PosterPhoto;

  factory PosterPhoto.fromJson(Map<String, dynamic> json) => _$PosterPhotoFromJson(json);
}

@freezed
abstract class PosterTemplate with _$PosterTemplate {
  const factory PosterTemplate({
    required int id,
    required String name,
    @Default(PosterTextTone.dark) PosterTextTone textTone,

    /// Ảnh nền 2 khổ; cùng null là mẫu "Cơ bản", vẽ theo bộ giao diện.
    String? backgroundPortraitUrl,
    String? backgroundSquareUrl,
  }) = _PosterTemplate;

  factory PosterTemplate.fromJson(Map<String, dynamic> json) => _$PosterTemplateFromJson(json);
}

@freezed
abstract class PosterSettingBody with _$PosterSettingBody {
  const factory PosterSettingBody({
    required int cityId,
    required int seasonId,
    required PosterAspect aspect,

    /// null là "Tự chọn lại" (AC-05).
    List<int>? selectedStampIds,
    int? templateId,
  }) = _PosterSettingBody;

  factory PosterSettingBody.fromJson(Map<String, dynamic> json) =>
      _$PosterSettingBodyFromJson(json);
}

extension PosterTemplateX on PosterTemplate {
  String? backgroundUrl(PosterAspect aspect) =>
      aspect == PosterAspect.portrait ? backgroundPortraitUrl : backgroundSquareUrl;
}

extension PosterDataX on PosterData {
  /// Mẫu đang dùng; máy chủ luôn trả ít nhất một mẫu (ADM-20 BR-01).
  PosterTemplate? get template =>
      templates.where((t) => t.id == templateId).firstOrNull ?? templates.firstOrNull;

  /// A2, E1: ảnh chọn trước (đúng thứ tự), rồi ảnh app tự chọn bù cho đủ khổ; thiếu thì thôi và app
  /// thay phần trống bằng con tem.
  List<int> idsFor(PosterAspect forAspect) {
    final valid = photos.map((p) => p.stampId).toSet();
    final chosen = <int>[
      ...?selectedStampIds?.where(valid.contains),
      for (final id in autoStampIds)
        if (!(selectedStampIds?.contains(id) ?? false)) id,
    ];
    return chosen.take(forAspect.photoCount).toList();
  }

  /// A5: số nhiệm vụ còn thiếu để mở poster.
  int get missing => (minStamps - stampCount).clamp(0, minStamps);
}
