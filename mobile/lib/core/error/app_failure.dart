import 'package:dio/dio.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';

/// Lỗi chuẩn hóa để UI hiện đúng thông báo MSG của SRS.
class AppFailure implements Exception {
  const AppFailure({
    required this.kind,
    this.msgCode,
    this.statusCode,
    this.detail,
    this.params = const {},
  });

  /// Chuyển lỗi Dio (ProblemDetail của backend) thành AppFailure.
  factory AppFailure.fromDio(DioException e) {
    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return const AppFailure(kind: FailureKind.network);
    }
    final data = e.response?.data;
    final status = e.response?.statusCode;
    if (data is Map<String, dynamic>) {
      final params = data['params'];
      return AppFailure(
        kind: status == 401 ? FailureKind.unauthorized : FailureKind.server,
        msgCode: data['code'] as String?,
        statusCode: status,
        detail: data['detail'] as String?,
        params: params is Map<String, dynamic> ? params : const {},
      );
    }
    return AppFailure(kind: FailureKind.server, statusCode: status);
  }

  final FailureKind kind;
  final String? msgCode;
  final int? statusCode;
  final String? detail;

  /// Giá trị cho chỗ trống `{tên}` trong nội dung MSG, theo tham số đang áp dụng (QĐ-47).
  final Map<String, dynamic> params;

  /// Thông tin MSG tương ứng (nếu backend trả mã có trong danh mục).
  MsgInfo? get msg => msgCode == null ? null : msgCatalog[msgCode];

  /// Nội dung MSG đã điền giá trị tham số; không có MSG thì dùng `detail` của backend.
  String? get message {
    final body = msg?.body;
    if (body == null || body.isEmpty) return detail;
    return fillMsgParams(body, params);
  }

  /// Lỗi 4xx không có MSG trong danh mục nhưng có `detail` (mã `ERR_*`: dữ liệu sai, không có quyền,
  /// không tìm thấy…): trả `detail` của máy chủ (đã là tiếng Việt) để hiện cho người dùng, giống
  /// `errorMessageOf` của web admin. Trường hợp khác trả `null`.
  String? get clientErrorDetail {
    final status = statusCode;
    if (status == null || status < 400 || status >= 500 || status == 401) return null;
    if (msg != null) return null;
    final text = detail?.trim();
    return text == null || text.isEmpty ? null : text;
  }

  @override
  String toString() => 'AppFailure($kind, $msgCode, $statusCode)';
}

enum FailureKind { network, unauthorized, server }
