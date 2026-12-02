import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_version.g.dart';

final _semverPattern = RegExp(r'^\d+\.\d+\.\d+$');

/// So sánh hai chuỗi phiên bản dạng `chính.phụ.vá` (APP-01 BR-04, APP-47 BR-07, V-02).
///
/// Trả về:
/// - `< 0` nếu [current] nhỏ hơn [target]
/// - `0` nếu bằng nhau
/// - `> 0` nếu [current] lớn hơn [target]
/// - `null` nếu một trong hai chuỗi không đúng định dạng `x.y.z` (V-02).
int? compareSemanticVersions(String current, String target) {
  if (!_semverPattern.hasMatch(current) || !_semverPattern.hasMatch(target)) {
    return null;
  }
  final curParts = current.split('.').map(int.parse).toList(growable: false);
  final tgtParts = target.split('.').map(int.parse).toList(growable: false);
  for (var i = 0; i < 3; i++) {
    final diff = curParts[i].compareTo(tgtParts[i]);
    if (diff != 0) return diff;
  }
  return 0;
}

/// Phiên bản app đang cài, đọc từ cấu hình build (khớp `pubspec.yaml` 0.1.0).
@Riverpod(keepAlive: true)
String appVersion(Ref ref) => const String.fromEnvironment('APP_VERSION', defaultValue: '0.1.0');
