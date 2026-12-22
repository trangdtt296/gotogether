/// Kết quả check-in hợp lệ (APP-17, mục 10 của docs/srs/APP-17.md). Không lưu trên máy (BR-07).
library;

import 'package:freezed_annotation/freezed_annotation.dart';

part 'checkin_models.freezed.dart';
part 'checkin_models.g.dart';

/// Kết quả gửi ảnh kép hợp lệ (APP-19): app mở APP-20.
@freezed
abstract class SubmitResult with _$SubmitResult {
  const factory SubmitResult({
    required int completionId,
    required DateTime completedAt,

    /// BR-03: điểm nhóm nhận theo độ khó.
    required int points,

    /// BR-02: số thành viên nhận tem, chụp lại lúc ghi nhận.
    required int memberCount,
  }) = _SubmitResult;

  factory SubmitResult.fromJson(Map<String, dynamic> json) => _$SubmitResultFromJson(json);
}

@freezed
abstract class CheckinResult with _$CheckinResult {
  const factory CheckinResult({
    required int attemptId,
    required DateTime checkinAt,

    /// BR-06: hạn gửi ảnh = min(2 phút, hạn chót tuần).
    required DateTime submitDeadlineAt,
    int? distanceM,
  }) = _CheckinResult;

  factory CheckinResult.fromJson(Map<String, dynamic> json) => _$CheckinResultFromJson(json);
}
