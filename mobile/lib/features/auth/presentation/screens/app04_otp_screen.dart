/// APP-04 Nhập mã OTP – docs/srs/APP-04.md
///
/// Khung đích điều hướng từ APP-49 (luồng chính bước 6); giao diện đầy đủ làm ở task APP-04.
library;

import 'package:gotogether/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Mục đích mã OTP: luồng 1 đăng ký (APP-49), luồng 2 đặt lại mật khẩu (APP-48).
enum OtpFlow { register, resetPassword }

/// Tham số khi mở APP-04 (truyền qua `extra` của go_router).
class App04OtpArgs {
  const App04OtpArgs({
    required this.email,
    required this.flow,
    required this.codeExpiresAt,
    required this.resendAvailableAt,
  });

  /// Email nhận mã.
  final String email;
  final OtpFlow flow;

  /// BR-01: mã hết hạn lúc này.
  final DateTime codeExpiresAt;

  /// BR-02: được gửi lại mã từ lúc này.
  final DateTime resendAvailableAt;
}

class App04OtpScreen extends StatelessWidget {
  const App04OtpScreen({super.key, required this.args});

  final App04OtpArgs args;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const GtAppBar(title: 'Nhập mã xác nhận'),
      body: Center(child: Text('APP-04 – đã gửi mã tới ${args.email} (đang phát triển)')),
    );
  }
}
