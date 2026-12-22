import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'analytics_tracker.g.dart';

/// Ghi nhận sự kiện đo lường theo mục "Sự kiện đo lường" của SRS (vd app_open, launch_route).
abstract interface class AnalyticsTracker {
  void track(String event, [Map<String, Object?> params = const {}]);
}

/// Nơi nhận sự kiện thật (KAN-20: Firebase Analytics). Tách ra để test không cần Firebase.
abstract interface class AnalyticsSink {
  Future<void> logEvent(String name, Map<String, Object> params);
}

/// KAN-20: bộ ghi sự kiện của app.
///
/// Firebase khởi tạo song song lúc mở app nên sự kiện đầu (app_open) có thể tới trước: giữ tạm
/// trong hàng đợi (tối đa [maxPending], bỏ cái cũ nhất) tới khi [attach] nơi nhận thì gửi hết;
/// Firebase không dùng được thì [detach] bỏ hàng đợi. Bản debug in log `[analytics] …`.
class AppAnalyticsTracker implements AnalyticsTracker {
  AppAnalyticsTracker({this.printInDebug = kDebugMode});

  static const maxPending = 50;

  final bool printInDebug;
  AnalyticsSink? _sink;
  bool _detached = false;
  final List<(String, Map<String, Object>)> _pending = [];

  /// Số sự kiện đang chờ gửi (cho test).
  int get pendingCount => _pending.length;

  @override
  void track(String event, [Map<String, Object?> params = const {}]) {
    if (printInDebug) debugPrint('[analytics] $event $params');
    final name = analyticsEventName(event);
    final clean = analyticsParams(params);
    final sink = _sink;
    if (sink != null) {
      _send(sink, name, clean);
    } else if (!_detached) {
      if (_pending.length >= maxPending) _pending.removeAt(0);
      _pending.add((name, clean));
    }
  }

  /// Firebase đã sẵn sàng: gửi các sự kiện đang chờ rồi gửi thẳng từ nay.
  void attach(AnalyticsSink sink) {
    _sink = sink;
    _detached = false;
    for (final (name, params) in _pending) {
      _send(sink, name, params);
    }
    _pending.clear();
  }

  /// Không có Firebase (chưa cấu hình, khởi tạo lỗi): bỏ hàng đợi, chỉ còn log debug.
  void detach() {
    _sink = null;
    _detached = true;
    _pending.clear();
  }

  void _send(AnalyticsSink sink, String name, Map<String, Object> params) {
    // Đo lường không được làm hỏng luồng chính: lỗi gửi thì bỏ qua
    unawaited(
      sink.logEvent(name, params).catchError((Object e) {
        if (printInDebug) debugPrint('[analytics] gửi lỗi: $e');
      }),
    );
  }
}

/// Firebase Analytics: tên sự kiện 1–40 ký tự, bắt đầu bằng chữ, chỉ chữ / số / `_`.
String analyticsEventName(String event) {
  final name = event.replaceAll(RegExp('[^A-Za-z0-9_]'), '_');
  return name.length > 40 ? name.substring(0, 40) : name;
}

/// Firebase Analytics chỉ nhận chuỗi (≤ 100 ký tự) hoặc số, tối đa 25 tham số, tên ≤ 40 ký tự.
/// Bỏ giá trị null; true / false thành chuỗi; danh sách nối bằng dấu phẩy; enum lấy tên.
Map<String, Object> analyticsParams(Map<String, Object?> params) {
  final result = <String, Object>{};
  for (final MapEntry(:key, :value) in params.entries) {
    if (value == null || result.length >= 25) continue;
    final name = analyticsEventName(key);
    result[name] = switch (value) {
      num() => value,
      Enum() => _short(value.name),
      Iterable() => _short(value.join(',')),
      _ => _short('$value'),
    };
  }
  return result;
}

String _short(String s) => s.length > 100 ? s.substring(0, 100) : s;

@Riverpod(keepAlive: true)
AnalyticsTracker analyticsTracker(Ref ref) => AppAnalyticsTracker();
