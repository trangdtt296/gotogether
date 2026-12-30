/// Dữ liệu APP-18 (mục 10 của docs/srs/APP-18.md): ảnh nằm trên máy, không gửi đi ở màn này.
library;

import 'package:flutter/foundation.dart';
import 'package:gotogether/core/time/vn_time.dart';
import 'package:gotogether/features/checkins/domain/checkin_models.dart';

/// BR-02: camera trước tự chụp sau 3 giây đếm ngược.
const frontCameraCountdownSeconds = 3;

/// BR-03, E2: còn dưới 30 giây thì đồng hồ đổi màu cảnh báo.
const captureWarnBefore = Duration(seconds: 30);

/// Tham số mở APP-18 sau khi check-in hợp lệ ở APP-17.
@immutable
class App18Args {
  const App18Args({
    required this.missionId,
    required this.groupId,
    required this.attemptId,
    required this.deadline,
    this.minFaces = 2,
  });

  final int missionId;
  final int groupId;
  final int attemptId;

  /// BR-07: số khuôn mặt tối thiểu trong ảnh kép, máy chủ trả lúc check-in.
  final int minFaces;

  /// Mốc hết giờ (BR-03): máy chủ cho thời lượng còn lại, app cộng vào giờ máy lúc nhận, không
  /// tính theo mốc giờ điện thoại của máy chủ.
  final DateTime deadline;
}

/// Ảnh kép đã ghép, kèm số khuôn mặt đếm được (BR-07), chuyển sang APP-19.
@immutable
class DualPhoto {
  const DualPhoto({required this.path, required this.faceCount, required this.capturedAt});

  /// Ảnh ghép ở thư mục tạm của app, không lưu vào thư viện ảnh (BR-06).
  final String path;
  final int faceCount;
  final DateTime capturedAt;
}

/// Thời gian còn lại tới [deadline]; không âm.
Duration captureRemaining(DateTime deadline, DateTime now) {
  final left = deadline.difference(now);
  return left.isNegative ? Duration.zero : left;
}

/// Nhãn đồng hồ "1:42".
String captureClockLabel(Duration remaining) {
  final seconds = (remaining.inMilliseconds / 1000).ceil();
  final m = seconds ~/ 60;
  final s = twoDigits(seconds % 60);
  return '$m:$s';
}

/// Tham số mở APP-20 sau khi gửi thành công ở APP-19.
@immutable
class App20Args {
  const App20Args({required this.result, required this.photo, required this.groupId});

  final SubmitResult result;

  /// Ảnh kép của lần này, nằm ở thư mục tạm; APP-20 xóa khi đóng.
  final DualPhoto photo;
  final int groupId;
}

/// BR-06: dòng trên thẻ ảnh kép, cách ghi cố định kể cả khi tên nhóm đã có chữ "Nhóm".
String completionGroupLine(String groupName) => 'Nhóm “$groupName” đã hoàn thành nhiệm vụ';

/// Dấu ngày trên con tem (BR-01): 23.11.2026.
String stampDateLabel(DateTime date) => formatStampDate(date.toLocal());
