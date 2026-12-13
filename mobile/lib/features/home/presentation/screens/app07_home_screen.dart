/// APP-07 Trang chủ (Tuần này) – docs/srs/APP-07.md
///
/// Khung màn hình (KAN-42): bố cục, trạng thái, đổi nhóm, đếm ngược, kéo làm mới. Dữ liệu tạm lấy
/// từ PreviewHomeRepository cho tới khi có API. Chưa làm: kiểm tra phiên khi mở app (A7–A9, E4,
/// E5, BR-14, BR-15), thành phố theo vị trí và banner MSG-07-03 (BR-01, A4), điều hướng sang các
/// màn chưa có (APP-08, 09, 12, 14, 15, 39). Banner Premium, chung kết, nhiệm vụ bí mật ẩn ở MVP
/// (BR-13, QĐ-65).
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/app/shell/main_tab_shell.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/home/domain/home_models.dart';
import 'package:gotogether/features/home/presentation/controllers/app07_home_controller.dart';
import 'package:gotogether/features/home/presentation/widgets/group_cards.dart';
import 'package:gotogether/features/home/presentation/widgets/group_picker_sheet.dart';
import 'package:gotogether/features/home/presentation/widgets/home_header.dart';
import 'package:gotogether/features/home/presentation/widgets/mission_section.dart';
import 'package:material_ui/material_ui.dart';

class App07HomeScreen extends ConsumerStatefulWidget {
  const App07HomeScreen({super.key});

  @override
  ConsumerState<App07HomeScreen> createState() => _App07HomeScreenState();
}

class _App07HomeScreenState extends ConsumerState<App07HomeScreen> {
  /// A5: ở nền quá 5 phút thì tự tải lại khi mở lên (GT-059).
  static const _backgroundReloadAfter = Duration(minutes: 5);

  final _scroll = ScrollController();
  late final AppLifecycleListener _lifecycle;
  DateTime? _pausedAt;
  Timer? _weekRolloverTimer;
  bool _bannerDismissed = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: () => _pausedAt = DateTime.now(),
      onShow: () {
        final pausedAt = _pausedAt;
        _pausedAt = null;
        if (pausedAt != null && DateTime.now().difference(pausedAt) > _backgroundReloadAfter) {
          unawaited(_refresh());
        }
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _weekRolloverTimer?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _refresh() {
    setState(() => _bannerDismissed = false);
    return ref.read(app07HomeControllerProvider.notifier).refresh();
  }

  /// A6: đúng 00:00:00 Thứ Hai (sau hạn chót tuần), màn hình đang mở thì tự tải lại.
  void _scheduleWeekRollover(DateTime weekEndsAt) {
    _weekRolloverTimer?.cancel();
    final wait = weekEndsAt.difference(DateTime.now()) + const Duration(seconds: 1);
    if (wait.isNegative) return;
    _weekRolloverTimer = Timer(wait, () => unawaited(_refresh()));
  }

  void _scrollToTop() {
    if (!_scroll.hasClients) return;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      _scroll.jumpTo(0);
    } else {
      _scroll.animateTo(0, duration: GtDurations.slow, curve: GtEasing.standard);
    }
  }

  // AC-04 / A2: mở bảng chọn nhóm.
  Future<void> _openGroupPicker(HomeData data) async {
    final result = await showGroupPickerSheet(
      context,
      groups: data.groups,
      selectedGroupId: data.selectedGroupId,
    );
    switch (result) {
      case GroupPicked(:final group) when group.id != data.selectedGroupId:
        await ref.read(app07HomeControllerProvider.notifier).selectGroup(group);
      case CreateGroupPicked() when mounted:
        await context.push(Routes.app12CreateGroup);
      case CreateGroupPicked() || GroupPicked() || null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    // BR-10, AC-10: bấm lại tab "Tuần này" thì cuộn lên đầu
    ref.listen(tabReselectProvider, (_, next) {
      if (next.tab == MainTab.thisWeek) _scrollToTop();
    });
    ref.listen(app07HomeControllerProvider, (_, next) {
      if (next case AsyncData(:final value)) _scheduleWeekRollover(value.weekEndsAt);
    });

    final state = ref.watch(app07HomeControllerProvider);
    final c = context.gt;
    final error = state.hasError && !state.isLoading ? state.error : null;

    return ColoredBox(
      color: c.surfacePage,
      child: Stack(
        children: [
          SafeArea(
            bottom: false,
            child: RefreshIndicator(
              // AC-09: kéo xuống để tải lại
              onRefresh: _refresh,
              color: c.action,
              child: CustomScrollView(
                controller: _scroll,
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      GtSpace.s6,
                      GtSpace.s3,
                      GtSpace.s6,
                      GtSpace.s8,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: switch (state) {
                        AsyncValue(:final value?) when error == null => _HomeContent(
                          data: value,
                          onSwitchGroup: () => unawaited(_openGroupPicker(value)),
                        ),
                        // E1, E2: khu nhiệm vụ và thẻ nhóm để rỗng (QĐ-15, QĐ-16)
                        _ when error != null => const SizedBox.shrink(),
                        _ => const HomeSkeleton(),
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          // E1 / E2: banner MSG-47-01 (mạng) / MSG-47-08 (máy chủ) ở đầu màn hình, không khóa app
          if (error != null && !_bannerDismissed)
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              child: _ErrorBannerView(
                banner: ErrorBanner.fromError(error),
                onRetry: () => unawaited(_refresh()),
                onDismiss: () => setState(() => _bannerDismissed = true),
              ),
            ),
        ],
      ),
    );
  }
}

class _ErrorBannerView extends StatelessWidget {
  const _ErrorBannerView({required this.banner, required this.onRetry, required this.onDismiss});

  final ErrorBanner banner;
  final VoidCallback onRetry;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final msg = banner.msg;
    return GtNetworkBanner(
      title: msg.title,
      message: msg.body,
      onRetry: onRetry,
      onDismiss: onDismiss,
    );
  }
}

class _HomeContent extends ConsumerWidget {
  const _HomeContent({required this.data, required this.onSwitchGroup});

  final HomeData data;
  final VoidCallback onSwitchGroup;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final group = data.selectedGroup;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HomeHeader(
          cityName: data.city.name,
          displayName: data.displayName,
          hasUnread: data.unreadNotifications > 0,
          // TODO(KAN-42): AC-01 mở APP-08, AC-02 mở APP-39 khi các màn này có route.
          onCityTap: () {},
          onBellTap: () {},
        ),
        const SizedBox(height: GtSpace.s4),
        if (group != null)
          GroupCard(
            group: group,
            completedCount: data.completedCount,
            weekPoints: data.weekPoints,
            canSwitch: data.canSwitchGroup,
            // TODO(KAN-42): AC-03 mở APP-15 của nhóm đang chọn.
            onTap: () {},
            onSwitch: onSwitchGroup,
          )
        else
          NoGroupCard(
            cityName: data.city.name,
            status: data.noGroupStatus,
            canSwitch: data.canSwitchGroup,
            onSwitch: onSwitchGroup,
            // AC-07. TODO(KAN-49): "Nhập mã" mở APP-14 khi màn này có route.
            onCreate: () => context.push(Routes.app12CreateGroup),
            onJoin: () {},
          ),
        const SizedBox(height: GtSpace.s6),
        MissionSectionHeader(weekEndsAt: data.weekEndsAt),
        const SizedBox(height: GtSpace.s3),
        MissionList(
          missions: data.missions,
          status: data.missionAreaStatus,
          cityName: data.city.name,
          showCompleted: group != null,
          onMissionTap: (m) {
            ref.read(app07HomeControllerProvider.notifier).trackMissionTap(m);
            // TODO(KAN-42): AC-05 mở APP-09 của nhiệm vụ.
          },
        ),
      ],
    );
  }
}
