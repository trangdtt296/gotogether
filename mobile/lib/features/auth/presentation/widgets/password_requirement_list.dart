import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/auth/domain/credential_rules.dart';
import 'package:material_ui/material_ui.dart';

/// Danh sách điều kiện mật khẩu dưới ô Mật khẩu (APP-52 mục 6 STT 5, BR-04, AC-03): mỗi điều kiện
/// đổi sang dấu tích xanh khi đạt, chưa đạt thì chấm xám. Trình đọc màn hình đọc từng điều kiện kèm
/// "đạt" / "chưa đạt" (mục 12).
class PasswordRequirementList extends StatelessWidget {
  const PasswordRequirementList({super.key, required this.rules, this.differentFromCurrent});

  final PasswordRules rules;

  /// APP-51 luồng chính bước 3: thêm điều kiện "Khác mật khẩu hiện tại"; `null` thì không hiện.
  final bool? differentFromCurrent;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: GtSpace.s4,
      runSpacing: GtSpace.s2,
      children: [
        _Requirement(label: '$passwordMinLength–$passwordMaxLength ký tự', met: rules.lengthOk),
        _Requirement(label: 'Chữ hoa, chữ thường, số, ký tự đặc biệt', met: rules.complexityOk),
        if (differentFromCurrent case final different?)
          _Requirement(label: 'Khác mật khẩu hiện tại', met: different),
      ],
    );
  }
}

class _Requirement extends StatelessWidget {
  const _Requirement({required this.label, required this.met});

  final String label;
  final bool met;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final color = met ? c.successText : c.textSecondary;
    return Semantics(
      label: '$label, ${met ? 'đạt' : 'chưa đạt'}',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: GtDurations.micro,
            width: 16,
            height: 16,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: met ? c.success : Colors.transparent,
              border: met ? null : Border.all(color: c.borderStrong, width: 2),
            ),
            child: met ? GtIcon(GtIconName.check, size: 12, color: c.textOnAccent) : null,
          ),
          const SizedBox(width: GtSpace.s2),
          Flexible(
            child: Text(
              label,
              style: GtTextStyles.bodySm.copyWith(color: color, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
