import 'package:gotogether/core/error/app_failure.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/design_system/widgets/gt_badge.dart';
import 'package:gotogether/design_system/widgets/gt_toast.dart';

/// Banner lỗi đầu màn hình, đóng được, không khóa app (APP-47 BR-02, QĐ-22): mất mạng (MSG-47-01)
/// hoặc máy chủ lỗi (MSG-47-08). Dùng chung cho state của mọi màn hình có form.
enum ErrorBanner {
  network(MsgCode.MSG_47_01),
  server(MsgCode.MSG_47_08);

  ErrorBanner(this.msgCode);

  final String msgCode;

  MsgInfo get msg => msgInfo(msgCode);

  /// Lỗi không thuộc nghiệp vụ của màn hình: mất mạng → [network], còn lại → [server].
  static ErrorBanner fromError(Object error) =>
      error is AppFailure && error.kind == FailureKind.network ? network : server;

  /// Lỗi màn hình không xử lý riêng (nhánh cuối của `switch (f.msgCode)`): 4xx có `detail` mà không
  /// có MSG thì hiện toast cảnh báo với `detail` và trả `null` (không bật banner); còn lại trả
  /// banner máy chủ lỗi [server] (MSG-47-08).
  static ErrorBanner? forUnhandled(AppFailure f, {void Function(String)? toast}) {
    final detail = f.clientErrorDetail;
    if (detail == null) return server;
    (toast ?? (m) => showGtToast(m, tone: GtTone.warning))(detail);
    return null;
  }
}
