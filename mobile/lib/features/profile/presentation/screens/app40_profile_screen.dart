/// APP-40 Hồ sơ cá nhân (tab "Tôi") – docs/srs/APP-40.md
///
/// Khung: mới có mục "Cài đặt" (AC-02) để vào APP-42. Thông tin người dùng, 3 ô số và các mục khác
/// làm ở task APP-40.
library;

import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

class App40ProfileScreen extends StatelessWidget {
  const App40ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return Scaffold(
      backgroundColor: c.surfacePage,
      appBar: const GtAppBar(title: 'Tôi', showBack: false),
      body: ListView(
        padding: const EdgeInsets.all(GtSpace.s5),
        children: [
          // STT 4: danh sách mục
          GtCard(
            padding: EdgeInsets.zero,
            child: GtListTile(
              title: 'Cài đặt',
              leading: GtIcon(GtIconName.settings, color: c.textSecondary),
              onTap: () => unawaited(context.push(Routes.app42Settings)),
            ),
          ),
        ],
      ),
    );
  }
}
