import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/support/domain/support_models.dart';
import 'package:material_ui/material_ui.dart';

/// Trạng thái báo cáo (APP-43 BR-08).
class SupportStatusBadge extends StatelessWidget {
  const SupportStatusBadge({required this.status, super.key});

  final SupportStatus status;

  @override
  Widget build(BuildContext context) {
    final (String label, GtTone tone, GtIconName icon) = switch (status) {
      SupportStatus.sent => ('Đã gửi', GtTone.info, GtIconName.clock),
      SupportStatus.inProgress => ('Đang xử lý', GtTone.warning, GtIconName.search),
      SupportStatus.responded => ('Đã phản hồi', GtTone.success, GtIconName.check),
      SupportStatus.closed => ('Đã đóng', GtTone.neutral, GtIconName.lock),
    };
    return GtBadge(label: label, tone: tone, icon: icon);
  }
}
