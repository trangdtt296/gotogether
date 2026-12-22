import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gotogether/features/auth/domain/login_models.dart';

part 'session_models.freezed.dart';
part 'session_models.g.dart';

/// Trạng thái phiên máy chủ trả khi mở app (APP-07 BR-14, V-04 → V-07).
@freezed
abstract class SessionStatus with _$SessionStatus {
  const factory SessionStatus({
    /// `ACTIVE` / `LOCKED` / `PENDING_DELETION`.
    required String accountStatus,
    required bool profileCompleted,
    required bool consentRequired,
    ConsentUpdate? consentUpdate,
  }) = _SessionStatus;

  factory SessionStatus.fromJson(Map<String, dynamic> json) => _$SessionStatusFromJson(json);
}

/// Nội dung bảng đồng ý điều khoản mới (A8, MSG-03-13).
@freezed
abstract class ConsentUpdate with _$ConsentUpdate {
  const factory ConsentUpdate({
    required List<ConsentDocument> documents,
    required DateTime updatedAt,
    String? changeSummary,
  }) = _ConsentUpdate;

  factory ConsentUpdate.fromJson(Map<String, dynamic> json) => _$ConsentUpdateFromJson(json);
}

/// Kết quả xét theo thứ tự ở BR-14, gặp điều kiện đúng đầu tiên.
enum SessionGate {
  ok('ok'),
  pendingDeletion('pending_deletion'),
  locked('locked'),
  consentRequired('consent_required'),
  profileIncomplete('profile_incomplete');

  SessionGate(this.analyticsValue);

  final String analyticsValue;

  static SessionGate of(SessionStatus s) {
    if (s.accountStatus == 'PENDING_DELETION') return pendingDeletion;
    if (s.accountStatus == 'LOCKED') return locked;
    if (s.consentRequired) return consentRequired;
    if (!s.profileCompleted) return profileIncomplete;
    return ok;
  }
}
