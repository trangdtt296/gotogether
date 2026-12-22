import 'package:json_annotation/json_annotation.dart';

/// Nhà cung cấp đăng nhập mạng xã hội (APP-03 A1, A9). Giá trị JSON là trường `provider` của
/// `/auth/login/social`.
enum SocialProvider {
  @JsonValue('GOOGLE')
  google('GOOGLE', 'Google'),
  @JsonValue('APPLE')
  apple('APPLE', 'Apple');

  SocialProvider(this.apiValue, this.label);

  /// Giá trị `provider` gửi lên `/auth/login/social`.
  final String apiValue;

  /// Tên hiển thị (MSG-03-07 đổi "Google" thành "Apple", A9 bước 4).
  final String label;
}
