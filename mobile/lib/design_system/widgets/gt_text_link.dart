import 'package:gotogether/design_system/theme/gt_theme.dart';
import 'package:gotogether/design_system/tokens/gt_tokens.g.dart';
import 'package:material_ui/material_ui.dart';

/// Nút dạng chữ (liên kết), vùng chạm tối thiểu 48dp. Có [prefix] thì hiện dạng
/// "Chưa có tài khoản? **Đăng ký ngay**" và bấm cả dòng đều được.
/// [onTap] `null` thì mờ đi và không bấm được.
class GtTextLink extends StatelessWidget {
  const GtTextLink({
    super.key,
    required this.label,
    required this.onTap,
    this.prefix,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onTap;

  /// Chữ thường đứng trước nhãn (vd "Đã có tài khoản? ").
  final String? prefix;

  /// `true`: chiếm hết bề ngang, chữ căn giữa. `false`: vừa đủ nội dung (đặt trong Row / Wrap).
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final enabled = onTap != null;
    final labelStyle = GtTextStyles.labelMd.copyWith(
      color: enabled ? c.actionText : c.textDisabled,
    );
    return Semantics(
      button: true,
      enabled: enabled,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(GtRadius.xs),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: GtSize.touchMin),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: GtSpace.s1),
            child: Center(
              widthFactor: expand ? null : 1,
              child: Text.rich(
                TextSpan(
                  text: prefix,
                  style: GtTextStyles.bodyMd.copyWith(color: c.textSecondary),
                  children: [TextSpan(text: label, style: labelStyle)],
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
