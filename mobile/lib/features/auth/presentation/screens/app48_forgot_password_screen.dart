/// APP-48 Quên mật khẩu – docs/srs/APP-48.md
///
/// Khung đích điều hướng từ APP-03 (AC-05); giao diện đầy đủ làm ở task APP-48.
library;

import 'package:gotogether/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

class App48ForgotPasswordScreen extends StatelessWidget {
  const App48ForgotPasswordScreen({super.key, this.prefillEmail});

  /// Email điền sẵn từ ô thứ nhất của APP-03 (APP-03 A2).
  final String? prefillEmail;

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: GtAppBar(title: 'Quên mật khẩu'),
      body: Center(child: Text('APP-48 Quên mật khẩu – đang phát triển')),
    );
  }
}
