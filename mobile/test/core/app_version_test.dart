import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/core/version/app_version.dart';

void main() {
  test('APP-01 BR-04 / APP-47 BR-07: so sánh phiên bản theo từng phần số nguyên', () {
    expect(compareSemanticVersions('1.2.0', '1.10.0'), isNegative);
    expect(compareSemanticVersions('1.10.0', '1.2.0'), isPositive);
    expect(compareSemanticVersions('1.0.0', '1.0.0'), 0);
    expect(compareSemanticVersions('2.0.0', '1.9.9'), isPositive);
  });

  test('APP-47 V-02: phiên bản sai định dạng thì trả null để bỏ qua', () {
    expect(compareSemanticVersions('1.0', '1.0.0'), isNull);
    expect(compareSemanticVersions('1.0.0', 'invalid'), isNull);
  });
}
