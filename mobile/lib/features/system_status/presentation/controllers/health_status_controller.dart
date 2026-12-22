import 'package:gotogether/core/network/api_guard.dart';
import 'package:gotogether/features/system_status/data/system_status_api.dart';
import 'package:gotogether/features/system_status/domain/health_status.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'health_status_controller.g.dart';

/// Trạng thái backend (kiểm tra sức khỏe máy chủ). Lỗi trả về `AppFailure` để UI hiện đúng MSG.
@riverpod
Future<HealthStatus> healthStatus(Ref ref) {
  final api = ref.watch(systemStatusApiProvider);
  return guardApi(api.health);
}
