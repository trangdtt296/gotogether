import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/proposals/domain/proposal_models.dart';
import 'package:material_ui/material_ui.dart';

/// Bảng trạng thái dùng chung APP-31, APP-44 (BR-01, QĐ-58).
class ProposalStatusBadge extends StatelessWidget {
  const ProposalStatusBadge({required this.status, this.weekNo, super.key});

  final ProposalStatus status;
  final int? weekNo;

  @override
  Widget build(BuildContext context) {
    final (String label, GtTone tone, GtIconName icon) = switch (status) {
      ProposalStatus.submitted => ('Đã gửi', GtTone.info, GtIconName.clock),
      ProposalStatus.needsInfo => ('Cần bổ sung', GtTone.danger, GtIconName.edit),
      ProposalStatus.approved => ('Đã duyệt', GtTone.success, GtIconName.check),
      ProposalStatus.scheduled => (
        weekNo == null ? 'Đã lên lịch' : 'Đã lên lịch tuần $weekNo',
        GtTone.success,
        GtIconName.calendar,
      ),
      ProposalStatus.rejected => ('Từ chối', GtTone.neutral, GtIconName.close),
    };
    return GtBadge(label: label, tone: tone, icon: icon);
  }
}
