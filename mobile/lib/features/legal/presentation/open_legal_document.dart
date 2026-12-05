/// Mở Điều khoản / Chính sách (APP-49 A5, AC-05; APP-03 AC-08; APP-42): trang web công khai của
/// phiên bản đang hiệu lực (ADM-26), hiện bằng trình duyệt trong app (Custom Tabs trên Android,
/// Safari View trên iOS) như phần lớn ứng dụng. Thay cho màn đọc trong app của QĐ-73
/// (docs/ba-notes.md).
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gotogether/app/env/app_env.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/design_system/widgets/gt_badge.dart';
import 'package:gotogether/design_system/widgets/gt_toast.dart';
import 'package:gotogether/features/legal/domain/legal_document.dart';
import 'package:url_launcher/url_launcher.dart';

/// Địa chỉ trang web của văn bản, vd `https://gotogether.vn/terms`.
Uri legalDocumentUri(String webBaseUrl, LegalDocumentType type) {
  final base = webBaseUrl.endsWith('/')
      ? webBaseUrl.substring(0, webBaseUrl.length - 1)
      : webBaseUrl;
  return Uri.parse('$base${type.webPath}');
}

/// Mở văn bản; đóng trình duyệt thì về đúng chỗ cũ, giữ nội dung đã nhập và trạng thái ô tích.
/// Máy không mở được trình duyệt thì báo bằng toast (MSG-47-08).
Future<void> openLegalDocument(BuildContext context, LegalDocumentType type) async {
  final env = ProviderScope.containerOf(context, listen: false).read(appEnvProvider);
  final uri = legalDocumentUri(env.webBaseUrl, type);
  var opened = false;
  try {
    opened = await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
  } on Exception {
    opened = false;
  }
  if (!opened) showGtToast(ErrorBanner.server.msg.body, tone: GtTone.warning);
}
