import 'package:freezed_annotation/freezed_annotation.dart';

/// Loại văn bản người dùng đồng ý (QĐ-45, ADM-26).
enum LegalDocumentType {
  /// Điều khoản sử dụng và Chính sách quyền riêng tư.
  @JsonValue('TERMS_PRIVACY')
  termsPrivacy('TERMS_PRIVACY', '/terms'),

  /// Chính sách dữ liệu nhạy cảm (vị trí GPS, ảnh có khuôn mặt).
  @JsonValue('SENSITIVE_DATA')
  sensitiveData('SENSITIVE_DATA', '/sensitive-data-policy');

  LegalDocumentType(this.apiValue, this.webPath);

  final String apiValue;

  /// Đường dẫn trang công khai trên web (ADM-26), ghép sau `WEB_BASE_URL`. Phải khớp
  /// `PUBLIC_LEGAL_DOCUMENTS` của admin-web.
  final String webPath;
}
