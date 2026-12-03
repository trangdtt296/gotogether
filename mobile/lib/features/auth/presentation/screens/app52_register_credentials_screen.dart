/// APP-52 Đăng ký – Bước 2: Tạo tên đăng nhập và mật khẩu – docs/srs/APP-52.md
///
/// Khung đích điều hướng từ APP-04 luồng 1 (BR-06); giao diện đầy đủ làm ở task APP-52.
library;

import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/auth/domain/otp_models.dart';
import 'package:material_ui/material_ui.dart';

class App52RegisterCredentialsScreen extends StatelessWidget {
  const App52RegisterCredentialsScreen({super.key, required this.session});

  /// Phiên đăng ký dùng 1 lần, 30 phút (BR-12 của APP-04). Chỉ giữ trong bộ nhớ.
  final VerifyOtpResponse session;

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: GtAppBar(title: 'Tạo tài khoản'),
      body: Center(child: Text('APP-52 Tạo tên đăng nhập và mật khẩu – đang phát triển')),
    );
  }
}
