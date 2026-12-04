import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/home/domain/home_models.dart';
import 'package:gotogether/features/home/domain/week_countdown.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'home_repository.g.dart';

/// Nguồn dữ liệu Trang chủ APP-07.
abstract interface class HomeRepository {
  /// Tải dữ liệu theo thành phố đang xem / nhóm đang chọn (BR-01, BR-04). Bỏ trống thì máy chủ
  /// chọn theo thành phố chính trong hồ sơ.
  Future<HomeData> load({int? cityId, int? groupId});
}

// TODO(KAN-42): thay bằng client gọi API trang chủ khi có backend (cities, missions, groups).
/// Dữ liệu xem trước cho khung màn hình, khớp dữ liệu mẫu dev (Mùa 1, tuần 1).
class PreviewHomeRepository implements HomeRepository {
  const PreviewHomeRepository();

  static const _hanoi = HomeCity(id: 1, name: 'Hà Nội');
  static const _hcm = HomeCity(id: 2, name: 'TP.HCM');
  static const _danang = HomeCity(id: 3, name: 'Đà Nẵng');

  static const _groups = [
    HomeGroup(id: 11, name: 'Nhóm Đi Đâu Đó', city: _hanoi, memberCount: 5, maxMembers: 10),
    HomeGroup(id: 12, name: 'Hội Cà Phê Sáng', city: _hcm, memberCount: 3, maxMembers: 10),
  ];

  static const _missions = {
    1: [
      HomeMission(
        id: 101,
        difficulty: GtDifficulty.easy,
        points: 1,
        title: 'Check-in Hồ Gươm',
        kind: MissionKind.singlePoint,
        place: 'Hồ Hoàn Kiếm, Hà Nội',
        completed: true,
      ),
      HomeMission(
        id: 102,
        difficulty: GtDifficulty.medium,
        points: 2,
        title: 'Ăn phở gánh Hàng Chiếu',
        kind: MissionKind.singlePoint,
        place: 'Hàng Chiếu, Hoàn Kiếm, Hà Nội',
      ),
      HomeMission(
        id: 103,
        difficulty: GtDifficulty.hard,
        points: 3,
        title: 'Đạp xe quanh Hồ Tây',
        kind: MissionKind.cityFree,
        place: 'Hà Nội',
      ),
    ],
    2: [
      HomeMission(
        id: 201,
        difficulty: GtDifficulty.easy,
        points: 1,
        title: 'Chụp ảnh Nhà thờ Đức Bà',
        kind: MissionKind.singlePoint,
        place: 'Công xã Paris, Quận 1, TP.HCM',
      ),
      HomeMission(
        id: 202,
        difficulty: GtDifficulty.medium,
        points: 2,
        title: 'Cà phê bệt Hàn Thuyên',
        kind: MissionKind.singlePoint,
        place: 'Đường Hàn Thuyên, Quận 1, TP.HCM',
      ),
      HomeMission(
        id: 203,
        difficulty: GtDifficulty.hard,
        points: 3,
        title: 'Đi bộ qua 3 cây cầu',
        kind: MissionKind.cityFree,
        place: 'TP.HCM',
      ),
    ],
    3: [
      HomeMission(
        id: 301,
        difficulty: GtDifficulty.easy,
        points: 1,
        title: 'Ngắm Cầu Rồng',
        kind: MissionKind.singlePoint,
        place: 'Cầu Rồng, Đà Nẵng',
      ),
      HomeMission(
        id: 302,
        difficulty: GtDifficulty.medium,
        points: 2,
        title: 'Bánh tráng cuốn thịt heo',
        kind: MissionKind.cityFree,
        place: 'Đà Nẵng',
      ),
    ],
  };

  @override
  Future<HomeData> load({int? cityId, int? groupId}) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    // BR-04: chọn nhóm thì thành phố đổi theo nhóm; đổi thành phố thì nhóm đổi theo thành phố.
    final byGroup = _groups.where((g) => g.id == groupId).firstOrNull;
    final city = byGroup?.city ?? _cityOf(cityId) ?? _hanoi;
    final group = _groups.where((g) => g.city.id == city.id).firstOrNull;
    final missions = (_missions[city.id] ?? const <HomeMission>[])
        .map((m) => group == null ? m.copyWith(completed: false) : m)
        .toList();
    return HomeData(
      displayName: 'Minh Anh',
      city: city,
      groups: _groups,
      selectedGroupId: group?.id,
      noGroupStatus: NoGroupStatus.none,
      missions: missions,
      missionAreaStatus: missions.length < 3
          ? MissionAreaStatus.incomplete
          : MissionAreaStatus.ready,
      weekPoints: group == null
          ? 0
          : missions.where((m) => m.completed).fold(0, (s, m) => s + m.points),
      weekEndsAt: weekEndOf(DateTime.now()),
      unreadNotifications: 2,
    );
  }

  HomeCity? _cityOf(int? id) => [_hanoi, _hcm, _danang].where((c) => c.id == id).firstOrNull;
}

@Riverpod(keepAlive: true)
HomeRepository homeRepository(Ref ref) => const PreviewHomeRepository();
