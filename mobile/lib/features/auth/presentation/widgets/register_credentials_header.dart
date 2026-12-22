import 'package:gotogether/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// APP-52 STT 2, 3: nhãn bước, tiêu đề, email đã xác thực (chỉ đọc, kèm huy hiệu "Đã xác thực").
class RegisterCredentialsHeader extends StatelessWidget {
  const RegisterCredentialsHeader({super.key, required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Bước 2 trên 2', style: GtTextStyles.caption.copyWith(color: c.textSecondary)),
        const SizedBox(height: GtSpace.s1),
        Semantics(
          header: true,
          child: Text(
            'Tạo tên đăng nhập và mật khẩu',
            style: GtTextStyles.displayXl.copyWith(color: c.textPrimary),
          ),
        ),
        const SizedBox(height: GtSpace.s3),
        Semantics(
          label: 'Email đã xác thực: $email',
          excludeSemantics: true,
          child: Row(
            children: [
              Flexible(
                child: Text(
                  email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GtTextStyles.bodyMd.copyWith(color: c.textSecondary),
                ),
              ),
              const SizedBox(width: GtSpace.s2),
              const GtBadge(label: 'Đã xác thực', icon: GtIconName.check, tone: GtTone.success),
            ],
          ),
        ),
      ],
    );
  }
}
