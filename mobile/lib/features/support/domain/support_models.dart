/// Dữ liệu APP-43 (docs/srs/APP-43.md).
library;

import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'support_models.freezed.dart';
part 'support_models.g.dart';

/// BR-02
const supportDescriptionMin = 10;
const supportDescriptionMax = 500;

/// BR-03
const supportMaxPhotos = 3;
const int supportPhotoMaxBytes = 10 * 1024 * 1024;

/// BR-01
enum SupportCategory {
  @JsonValue('SAFETY')
  safety('SAFETY', 'Sự cố an toàn tại địa điểm'),
  @JsonValue('MISSION_INFO')
  missionInfo('MISSION_INFO', 'Lỗi thông tin hoặc GPS của nhiệm vụ'),
  @JsonValue('PAYMENT_TICKET')
  paymentTicket('PAYMENT_TICKET', 'Vấn đề thanh toán hoặc vé'),
  @JsonValue('APP_BUG')
  appBug('APP_BUG', 'Lỗi kỹ thuật ứng dụng'),
  @JsonValue('OTHER')
  other('OTHER', 'Khác');

  SupportCategory(this.apiValue, this.label);

  final String apiValue;
  final String label;

  /// BR-09, QĐ-65: MVP ẩn "Vấn đề thanh toán hoặc vé".
  static final List<SupportCategory> selectable = [
    for (final c in values)
      if (c != paymentTicket) c,
  ];

  static SupportCategory? fromApi(String? value) =>
      selectable.where((c) => c.apiValue == value).firstOrNull;
}

/// BR-08
enum SupportStatus {
  @JsonValue('NEW')
  sent,
  @JsonValue('IN_PROGRESS')
  inProgress,
  @JsonValue('RESPONDED')
  responded,
  @JsonValue('CLOSED')
  closed,
}

/// Ảnh đính kèm đã nén, sẵn sàng tải lên.
@immutable
class SupportPhoto {
  const SupportPhoto({required this.bytes, required this.isPng});

  final Uint8List bytes;
  final bool isPng;
}

/// "Báo cáo của tôi" (A3).
@freezed
abstract class MySupportReports with _$MySupportReports {
  const factory MySupportReports({
    required String accountCode,
    required List<MySupportReport> items,
  }) = _MySupportReports;

  factory MySupportReports.fromJson(Map<String, dynamic> json) => _$MySupportReportsFromJson(json);
}

@freezed
abstract class MySupportReport with _$MySupportReport {
  const factory MySupportReport({
    required int id,
    required SupportCategory category,
    required String description,
    required SupportStatus status,
    required DateTime submittedAt,
    String? responseText,
    DateTime? respondedAt,
  }) = _MySupportReport;

  factory MySupportReport.fromJson(Map<String, dynamic> json) => _$MySupportReportFromJson(json);
}

@freezed
abstract class SupportReportCreated with _$SupportReportCreated {
  const factory SupportReportCreated({required int id}) = _SupportReportCreated;

  factory SupportReportCreated.fromJson(Map<String, dynamic> json) =>
      _$SupportReportCreatedFromJson(json);
}
