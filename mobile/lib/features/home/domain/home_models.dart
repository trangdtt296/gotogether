/// Dữ liệu Trang chủ APP-07 (mục 11 Dữ liệu sử dụng của docs/srs/APP-07.md).
library;

import 'package:gotogether/design_system/design_system.dart';

/// Thành phố đang xem (BR-01).
class HomeCity {
  const HomeCity({required this.id, required this.name});

  final int id;
  final String name;
}

/// Một nhóm của người dùng (BR-04, BR-12). Mỗi thành phố người dùng có tối đa 1 nhóm.
class HomeGroup {
  const HomeGroup({
    required this.id,
    required this.name,
    required this.city,
    required this.memberCount,
    required this.maxMembers,
    this.avatarUrl,
  });

  final int id;
  final String name;
  final HomeCity city;
  final int memberCount;

  /// Số thành viên tối đa, đọc từ tham số hệ thống (ADM-22), không ghi cứng.
  final int maxMembers;

  /// Ảnh nhóm do trưởng nhóm đặt (APP-12, APP-16); `null` thì dùng avatar mặc định (BR-12).
  final String? avatarUrl;
}

/// Loại nhiệm vụ: một điểm (hiện địa điểm) hoặc tự do trong thành phố (hiện khu vực) – BR-06.
enum MissionKind { singlePoint, cityFree }

/// Một thẻ nhiệm vụ tuần (BR-02, BR-06).
class HomeMission {
  const HomeMission({
    required this.id,
    required this.difficulty,
    required this.points,
    required this.title,
    required this.kind,
    required this.place,
    this.completed = false,
  });

  final int id;
  final GtDifficulty difficulty;
  final int points;
  final String title;
  final MissionKind kind;

  /// Địa điểm (nhiệm vụ một điểm) hoặc khu vực (nhiệm vụ tự do).
  final String place;

  /// Nhóm đang chọn đã hoàn thành nhiệm vụ này (dấu "Đã xong").
  final bool completed;

  HomeMission copyWith({bool? completed}) => HomeMission(
    id: id,
    difficulty: difficulty,
    points: points,
    title: title,
    kind: kind,
    place: place,
    completed: completed ?? this.completed,
  );
}

/// Trạng thái khu nhiệm vụ (V-01).
enum MissionAreaStatus {
  /// Đủ 3 nhiệm vụ.
  ready,

  /// Vài giây giao tuần lúc 00:00:00 Thứ Hai, máy chủ chưa trả nhiệm vụ mới: MSG-07-02 (A6).
  weekRollover,

  /// Ngoài khung giao tuần mà admin chưa xếp đủ 3 nhiệm vụ: MSG-07-05 (E3).
  incomplete,
}

/// Trạng thái thẻ nhóm khi chưa có nhóm ở thành phố đang xem (A3).
enum NoGroupStatus {
  /// Thẻ "Bạn chưa có nhóm" với 2 nút "Tạo nhóm", "Nhập mã nhóm".
  none,

  /// Đã gửi yêu cầu tham gia (APP-14), chờ trưởng nhóm duyệt (GT-038).
  pendingApproval,
}

/// Toàn bộ dữ liệu một lần tải Trang chủ.
class HomeData {
  const HomeData({
    required this.displayName,
    required this.city,
    required this.groups,
    required this.selectedGroupId,
    required this.noGroupStatus,
    required this.missions,
    required this.missionAreaStatus,
    required this.weekPoints,
    required this.weekEndsAt,
    required this.unreadNotifications,
  });

  final String displayName;
  final HomeCity city;

  /// Mọi nhóm của người dùng, kể cả ở thành phố khác (BR-04).
  final List<HomeGroup> groups;

  /// Nhóm của thành phố đang xem; `null` khi chưa có nhóm ở thành phố này.
  final int? selectedGroupId;
  final NoGroupStatus noGroupStatus;

  /// Nhiệm vụ đã xếp, theo thứ tự Dễ, Vừa, Khó (BR-02). Có thể thiếu khi [missionAreaStatus] khác
  /// [MissionAreaStatus.ready].
  final List<HomeMission> missions;
  final MissionAreaStatus missionAreaStatus;

  /// Tổng điểm tuần của nhóm đang chọn (BR-05).
  final int weekPoints;

  /// Hạn chót tuần: 23:59:59 Chủ nhật giờ Việt Nam (BR-02, QĐ-50).
  final DateTime weekEndsAt;

  /// Số thông báo chưa đọc (BR-09).
  final int unreadNotifications;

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
