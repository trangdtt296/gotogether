import 'package:dio/dio.dart';

import '../messages/msg_catalog.g.dart';

/// Lỗi chuẩn hóa để UI hiện đúng thông báo MSG của SRS.
class AppFailure implements Exception {
  const AppFailure({required this.kind, this.msgCode, this.statusCode, this.detail});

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
      return AppFailure(
        kind: status == 401 ? FailureKind.unauthorized : FailureKind.server,
        msgCode: data['code'] as String?,
        statusCode: status,
        detail: data['detail'] as String?,
      );
    }
    return AppFailure(kind: FailureKind.server, statusCode: status);
  }

  final FailureKind kind;
  final String? msgCode;
  final int? statusCode;
  final String? detail;

  /// Thông tin MSG tương ứng (nếu backend trả mã có trong danh mục).
  MsgInfo? get msg => msgCode == null ? null : msgCatalog[msgCode];

  @override
  String toString() => 'AppFailure($kind, $msgCode, $statusCode)';
}

enum FailureKind { network, unauthorized, server }
