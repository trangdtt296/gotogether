/// Kết quả check-in hợp lệ (APP-17, mục 10 của docs/srs/APP-17.md). Không lưu trên máy (BR-07).
library;

import 'package:freezed_annotation/freezed_annotation.dart';

part 'checkin_models.freezed.dart';
part 'checkin_models.g.dart';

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
