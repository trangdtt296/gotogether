import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_attestation.g.dart';

/// Tạo mã xác thực ứng dụng gửi kèm yêu cầu đăng nhập: App Attest (iOS), Play Integrity (Android)
/// (APP-03 BR-13, QĐ-47).
abstract interface class AppAttestation {
  /// Mã xác thực; `null` khi thiết bị không tạo được mã (máy chủ áp ngưỡng chặt hơn).
  Future<String?> token();
}

/// Bản tạm khi chưa tích hợp Play Integrity / App Attest: luôn báo thiết bị không hỗ trợ.
///
// TODO(KAN-24): BR-13 gọi Play Integrity API / App Attest thật.
class UnsupportedAppAttestation implements AppAttestation {
  const UnsupportedAppAttestation();

  @override
  Future<String?> token() async => null;
}

@Riverpod(keepAlive: true)
AppAttestation appAttestation(Ref ref) => const UnsupportedAppAttestation();
