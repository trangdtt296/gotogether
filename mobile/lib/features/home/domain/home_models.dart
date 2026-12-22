/// Dữ liệu Trang chủ APP-07 (mục 11 Dữ liệu sử dụng của docs/srs/APP-07.md). Không lưu trên máy
/// (QĐ-15).
library;

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gotogether/design_system/design_system.dart';

part 'home_models.freezed.dart';
part 'home_models.g.dart';

/// Thành phố (BR-01).
@freezed
abstract class HomeCity with _$HomeCity {
  const factory HomeCity({required int id, required String name}) = _HomeCity;

  factory HomeCity.fromJson(Map<String, dynamic> json) => _$HomeCityFromJson(json);
}

/// Một dòng ở bảng chọn thành phố (APP-08 STT 3).
@freezed
abstract class HomeCityOption with _$HomeCityOption {
  const factory HomeCityOption({
    required int id,
    required String name,

    /// Số nhiệm vụ tuần này (BR-04); `null` khi thành phố chưa mở mùa (QĐ-77).
    int? missionCount,
  }) = _HomeCityOption;

  factory HomeCityOption.fromJson(Map<String, dynamic> json) => _$HomeCityOptionFromJson(json);
}

/// Dữ liệu bảng chọn thành phố (APP-08).
@freezed
abstract class HomeCityList with _$HomeCityList {
  const factory HomeCityList({
    required List<HomeCityOption> cities,

    /// Thành phố chứa vị trí hiện tại (BR-03); `null` khi ở ngoài hoặc không gửi vị trí.
    int? nearbyCityId,
  }) = _HomeCityList;

  factory HomeCityList.fromJson(Map<String, dynamic> json) => _$HomeCityListFromJson(json);
}

/// Một nhóm của người dùng (BR-04, BR-12). Mỗi thành phố người dùng có tối đa 1 nhóm.
@freezed
abstract class HomeGroup with _$HomeGroup {
  const factory HomeGroup({
    required int id,
    required String name,
    required HomeCity city,
    required int memberCount,

    /// Ảnh nhóm do trưởng nhóm đặt (APP-12, APP-16); `null` thì dùng avatar mặc định (BR-12).
    String? avatarUrl,
  }) = _HomeGroup;

  factory HomeGroup.fromJson(Map<String, dynamic> json) => _$HomeGroupFromJson(json);
}

GtDifficulty _difficulty(String value) => GtDifficulty.values.byName(value.toLowerCase());

/// Một thẻ nhiệm vụ tuần (BR-02, BR-06).
@freezed
abstract class HomeMission with _$HomeMission {
  const factory HomeMission({
    required int id,
    @JsonKey(fromJson: _difficulty) required GtDifficulty difficulty,
    required int points,
    required String title,

    /// Địa điểm (nhiệm vụ một điểm) hoặc khu vực (nhiệm vụ tự do).
    required String place,

    /// Nhóm đang chọn đã hoàn thành nhiệm vụ này (dấu "Đã xong").
    @Default(false) bool completed,
  }) = _HomeMission;

  factory HomeMission.fromJson(Map<String, dynamic> json) => _$HomeMissionFromJson(json);
}

/// Điểm từng mức, để ô chưa có nhiệm vụ vẫn ghi điểm.
@freezed
abstract class HomeMissionPoints with _$HomeMissionPoints {
  const factory HomeMissionPoints({required int easy, required int medium, required int hard}) =
      _HomeMissionPoints;

  const HomeMissionPoints._();

  factory HomeMissionPoints.fromJson(Map<String, dynamic> json) =>
      _$HomeMissionPointsFromJson(json);

  int of(GtDifficulty difficulty) => switch (difficulty) {
    GtDifficulty.easy => easy,
    GtDifficulty.medium => medium,
    GtDifficulty.hard => hard,
  };
}

/// Trạng thái khu nhiệm vụ (V-01).
enum MissionAreaStatus {
  /// Đủ 3 nhiệm vụ.
  @JsonValue('READY')
  ready,

  /// Vài giây giao tuần, máy chủ chưa trả nhiệm vụ mới: MSG-07-02 (A6).
  @JsonValue('WEEK_ROLLOVER')
  weekRollover,

  /// Ngoài khung giao tuần mà admin chưa xếp đủ 3 nhiệm vụ: ô còn thiếu ghi chữ (E3).
  @JsonValue('INCOMPLETE')
  incomplete,

  /// Thành phố chưa mở mùa: MSG-07-06 (E6).
  @JsonValue('NO_SEASON')
  noSeason,
}

/// Toàn bộ dữ liệu một lần tải Trang chủ.
@freezed
abstract class HomeData with _$HomeData {
  const factory HomeData({
    required String displayName,
    required HomeCity city,

    /// Mọi nhóm của người dùng, kể cả ở thành phố khác (BR-04).
    required List<HomeGroup> groups,

    /// Số thành viên tối đa, đọc từ tham số hệ thống (ADM-22).
    required int maxMembers,

    /// Nhiệm vụ đã xếp, theo thứ tự Dễ, Vừa, Khó (BR-02).
    required List<HomeMission> missions,
    required MissionAreaStatus missionAreaStatus,
    required HomeMissionPoints missionPoints,

    /// Tổng điểm tuần của nhóm đang chọn (BR-05).
    required int weekPoints,
    required DateTime serverTime,

    /// Số thông báo chưa đọc (BR-09).
    required int unreadNotifications,

    /// Nhóm của thành phố đang xem; `null` khi chưa có nhóm ở thành phố này.
    int? selectedGroupId,

    /// Đã gửi yêu cầu vào nhóm ở thành phố này, chờ trưởng nhóm duyệt (GT-038).
    @Default(false) bool pendingApproval,

    /// Thành phố đang đứng khi khác thành phố đang xem (A4).
    HomeCity? nearbyCity,

    /// Hạn chót tuần theo mùa (QĐ-75); `null` khi đang ngoài mùa.
    DateTime? weekEndsAt,

    /// Giờ bắt đầu tuần chơi kế tiếp, để app tự đặt nhắc (APP-39 BR-03, QĐ-82); `null` khi không
    /// còn tuần sau.
    DateTime? nextWeekStartsAt,

    /// Giờ máy chủ trừ giờ máy, để đếm ngược theo giờ máy chủ (mục 12).
    @Default(Duration.zero) Duration clockOffset,
  }) = _HomeData;

  const HomeData._();

  factory HomeData.fromJson(Map<String, dynamic> json) => _$HomeDataFromJson(json);

  HomeGroup? get selectedGroup {
    for (final g in groups) {
      if (g.id == selectedGroupId) return g;
    }
    return null;
  }

  /// BR-05: số nhiệm vụ nhóm đã hoàn thành trên 3 (không tính nhiệm vụ bí mật).
  int get completedCount => selectedGroupId == null ? 0 : missions.where((m) => m.completed).length;

  /// BR-04: nút "Đổi nhóm" hiện khi có ít nhất 1 nhóm khác nhóm đang chọn.
  bool get canSwitchGroup => groups.any((g) => g.id != selectedGroupId);
}
