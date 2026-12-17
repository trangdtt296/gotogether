import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/network/api_guard.dart';
import 'package:gotogether/features/passport/data/collection_api.dart';
import 'package:gotogether/features/passport/domain/collection_models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app26_collection_controller.g.dart';

/// APP-26: mỗi lần mở lấy lại từ máy chủ, máy chủ trao huy hiệu mới đạt ngay lúc này.
@riverpod
Future<CollectionData> app26Collection(Ref ref) async {
  final data = await guardApi(ref.watch(collectionApiProvider).getCollection);
  // Mục 10: collection_view
  ref.read(analyticsTrackerProvider).track('collection_view', {
    'stampCount': data.stampCount,
    'badgeCount': data.badges.where((b) => b.earned).length,
  });
  return data;
}
