/// APP-50 Đặt mật khẩu mới – docs/srs/APP-50.md
///
/// Khung đích điều hướng từ APP-04 luồng 2 (BR-06); giao diện đầy đủ làm ở task APP-50.
library;

import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/auth/domain/otp_models.dart';
import 'package:material_ui/material_ui.dart';

class App50ResetPasswordScreen extends StatelessWidget {
  const App50ResetPasswordScreen({super.key, required this.session});

  /// Phiên đặt lại mật khẩu dùng 1 lần, 10 phút (BR-07 của APP-04). Chỉ giữ trong bộ nhớ.
  final VerifyOtpResponse session;

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: GtAppBar(title: 'Đặt mật khẩu mới'),
      body: Center(child: Text('APP-50 Đặt mật khẩu mới – đang phát triển')),
    );
  }
}
