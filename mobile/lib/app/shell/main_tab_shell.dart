import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'main_tab_shell.g.dart';

/// 5 tab của thanh điều hướng dưới (APP-07 BR-10), dùng chung cho 5 màn hình chính.
enum MainTab {
  thisWeek('Trang chủ', GtIconName.home),
  groups('Nhóm', GtIconName.group),
  passport('Hộ chiếu', GtIconName.passport),
  leaderboard('Xếp hạng', GtIconName.leaderboard),
  profile('Hồ sơ', GtIconName.profile);

  MainTab(this.label, this.icon);

  final String label;
  final GtIconName icon;
}

/// Tín hiệu bấm lại tab đang mở (BR-10: cuộn lên đầu màn hình). Màn hình của tab nghe provider
/// này và cuộn danh sách của mình lên đầu.
@Riverpod(keepAlive: true)
class TabReselect extends _$TabReselect {
  @override
  ({MainTab tab, int count}) build() => (tab: MainTab.thisWeek, count: 0);

  void reselect(MainTab tab) => state = (tab: tab, count: state.count + 1);
}

/// Khung chung của 5 màn hình chính: nội dung tab + thanh điều hướng dưới (STT 10 của APP-07).
class MainTabShell extends ConsumerWidget {
  const MainTabShell({super.key, required this.current, required this.child});

  final MainTab current;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: child,
      bottomNavigationBar: GtBottomNav(
        items: [for (final t in MainTab.values) GtBottomNavItem(icon: t.icon, label: t.label)],
        currentIndex: current.index,
        onTap: (i) {
          final tab = MainTab.values[i];
          // AC-10: bấm lại tab đang mở thì cuộn lên đầu
          if (tab == current) {
            ref.read(tabReselectProvider.notifier).reselect(tab);
            return;
          }
          switch (tab) {
            case MainTab.thisWeek:
              context.go(Routes.app07Home);
            case MainTab.groups:
              context.go(Routes.app11Groups);
            case MainTab.profile:
              context.go(Routes.app40Profile);
            case MainTab.passport:
              context.go(Routes.app22Passport);
            case MainTab.leaderboard:
              context.go(Routes.app27Leaderboard);
          }
        },
      ),
    );
  }
}
