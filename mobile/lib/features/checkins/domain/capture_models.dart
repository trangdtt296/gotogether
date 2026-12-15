/// Dữ liệu APP-18 (mục 10 của docs/srs/APP-18.md): ảnh nằm trên máy, không gửi đi ở màn này.
library;

import 'package:flutter/foundation.dart';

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
  });

  final int missionId;
  final int groupId;
  final int attemptId;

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
  final s = (seconds % 60).toString().padLeft(2, '0');
  return '$m:$s';
}
