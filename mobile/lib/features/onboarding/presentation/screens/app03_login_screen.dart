/// APP-03 Đăng nhập – docs/srs/APP-03.md
///
/// Khung đích điều hướng từ APP-01 (nhận MSG-01-04 / MSG-01-05); giao diện đầy đủ làm ở KAN-24.
library;

import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/design_system/tokens/gt_tokens.g.dart';
import 'package:gotogether/design_system/widgets/gt_badge.dart';
import 'package:gotogether/design_system/widgets/gt_dialog.dart';
import 'package:gotogether/features/onboarding/presentation/controllers/app01_splash_controller.dart';
import 'package:material_ui/material_ui.dart';

class App03LoginScreen extends StatefulWidget {
  const App03LoginScreen({super.key, this.initialNotice});

  final SplashNavNotice? initialNotice;

  @override
  State<App03LoginScreen> createState() => _App03LoginScreenState();
}

class _App03LoginScreenState extends State<App03LoginScreen> {
  bool _noticeShown = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_noticeShown || widget.initialNotice == null) return;
    _noticeShown = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => _showInitialNotice());
  }

  Future<void> _showInitialNotice() async {
    if (!mounted) return;
    switch (widget.initialNotice) {
      case SplashNavNotice.sessionExpired:
        // APP-01 E2: toast MSG-01-04 tự ẩn sau 3 giây trên APP-03.
        final msg = msgCatalog[MsgCode.MSG_01_04]!;
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(msg.body), duration: const Duration(seconds: 3)));
      case SplashNavNotice.accountLocked:
        // APP-01 E3: popup MSG-01-05 trên APP-03 với nút "Đã hiểu".
        final msg = msgCatalog[MsgCode.MSG_01_05]!;
        await showGtDialog(
          context,
          title: msg.title,
          body: msg.body,
          confirmLabel: msg.buttons,
          icon: GtIconName.lock,
          tone: GtTone.danger,
        );
      case SplashNavNotice.reconsentRequired:
      case null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text('APP-03 Đăng nhập – đang phát triển')));
  }
}
