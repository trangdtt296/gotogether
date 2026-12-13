import 'package:freezed_annotation/freezed_annotation.dart';

part 'group_models.freezed.dart';
part 'group_models.g.dart';

/// Tab "Nhóm" (APP-11, mục 10): không lưu trên máy (QĐ-15).
@freezed
abstract class MyGroups with _$MyGroups {
  const factory MyGroups({
    /// BR-05, ADM-22: giới hạn thành viên đọc từ máy chủ, không ghi cứng.
    required int minMembers,
    required int maxMembers,

    /// Đã xếp theo hoạt động gần nhất (BR-02).
    required List<MyGroup> groups,
  }) = _MyGroups;

  factory MyGroups.fromJson(Map<String, dynamic> json) => _$MyGroupsFromJson(json);
}

/// Một thẻ nhóm (BR-03).
@freezed
abstract class MyGroup with _$MyGroup {
  const factory MyGroup({
    required int id,
    required String name,
    required int cityId,
    required String cityName,
    required int memberCount,
    required bool leader,
    required int weekCompletedCount,
    required int seasonPoints,
    String? avatarUrl,

    /// `null`: chưa xếp hạng (BR-04).
    int? rank,
  }) = _MyGroup;

  factory MyGroup.fromJson(Map<String, dynamic> json) => _$MyGroupFromJson(json);
}
