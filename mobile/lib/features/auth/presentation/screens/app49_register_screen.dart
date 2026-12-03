/// APP-49 Đăng ký – docs/srs/APP-49.md
///
/// Khung đích điều hướng từ APP-03 (AC-07); giao diện đầy đủ làm ở task APP-49.
library;

import 'package:gotogether/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

class App49RegisterScreen extends StatelessWidget {
  const App49RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: GtAppBar(title: 'Đăng ký'),
      body: Center(child: Text('APP-49 Đăng ký – đang phát triển')),
    );
  }
}
