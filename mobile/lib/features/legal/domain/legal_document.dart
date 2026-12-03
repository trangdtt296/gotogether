import 'package:freezed_annotation/freezed_annotation.dart';

part 'legal_document.freezed.dart';
part 'legal_document.g.dart';

/// Loại văn bản người dùng đồng ý (QĐ-45, ADM-26).
enum LegalDocumentType {
  /// Điều khoản sử dụng và Chính sách quyền riêng tư.
  @JsonValue('TERMS_PRIVACY')
  termsPrivacy('TERMS_PRIVACY', 'Điều khoản và quyền riêng tư'),

  /// Chính sách dữ liệu nhạy cảm (vị trí GPS, ảnh có khuôn mặt).
  @JsonValue('SENSITIVE_DATA')
  sensitiveData('SENSITIVE_DATA', 'Chính sách dữ liệu nhạy cảm');

  LegalDocumentType(this.apiValue, this.title);

  final String apiValue;

  /// Tiêu đề màn hình đọc văn bản.
  final String title;
}

/// `GET /public/legal-documents/{type}`: phiên bản đang hiệu lực.
@freezed
abstract class LegalDocument with _$LegalDocument {
  const factory LegalDocument({
    required int id,
    required LegalDocumentType type,
    required int versionNo,
    required DateTime effectiveAt,
    required String content,
  }) = _LegalDocument;

  factory LegalDocument.fromJson(Map<String, dynamic> json) => _$LegalDocumentFromJson(json);
}
