import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/network/api_guard.dart';
import 'package:gotogether/features/missions/data/missions_api.dart';
import 'package:gotogether/features/missions/domain/mission_models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app09_mission_controller.g.dart';

/// Chi tiết một nhiệm vụ (APP-09). Mỗi lần mở lấy lại từ máy chủ (QĐ-15).
@riverpod
Future<MissionDetail> app09Mission(Ref ref, int missionId) async {
  final mission = await guardApi(() => ref.watch(missionsApiProvider).getMission(missionId));
  ref.read(analyticsTrackerProvider).track('mission_view', {
    'missionId': mission.id,
    'source': 'home',
    'groupStatus': mission.groupStatus.name,
  });
  return mission;
}
