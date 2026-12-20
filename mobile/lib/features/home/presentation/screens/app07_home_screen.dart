/// APP-07 Trang chủ (Tuần này) – docs/srs/APP-07.md
///
/// Chưa làm: điều hướng sang APP-39. Banner Premium, chung kết, nhiệm vụ
/// bí mật ẩn ở MVP (BR-13, QĐ-65).
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/app/shell/main_tab_shell.dart';
import 'package:gotogether/core/error/app_failure.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/time/vn_time.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/auth/domain/login_notice.dart';
import 'package:gotogether/features/auth/domain/session_models.dart';
import 'package:gotogether/features/auth/presentation/auth_route_args.dart';
import 'package:gotogether/features/auth/presentation/controllers/session_check_controller.dart';
import 'package:gotogether/features/auth/presentation/widgets/login_dialogs.dart';
import 'package:gotogether/features/home/domain/home_models.dart';
import 'package:gotogether/features/home/presentation/controllers/app07_home_controller.dart';
import 'package:gotogether/features/home/presentation/widgets/city_picker_sheet.dart';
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
  bool _covered = false;
  bool _consentShowing = false;

  @override
  void initState() {
    super.initState();
    // Quay về tab Trang chủ: dùng dữ liệu đang giữ, chỉ tải lại khi đã cũ quá 5 phút (A5)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // Dữ liệu giữ lại từ lần mở trước vẫn cần hẹn giờ đổi tuần (A6)
      if (ref.read(app07HomeControllerProvider).value case final data?) _scheduleWeekRollover(data);
      if (ref.read(app07HomeControllerProvider.notifier).isStale) unawaited(_refresh());
    });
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
    // BR-14: xử lý kết quả kiểm tra phiên, kể cả khi đã có sẵn lúc mở màn
    ref.listenManual(sessionCheckProvider, (_, next) {
      if (next case AsyncData(:final value) when !next.isLoading) {
        WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_handleSession(value)));
      }
    }, fireImmediately: true);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Màn bị màn khác che thì ticker tắt; bật lại nghĩa là vừa quay về (A3 bước 2)
    final visible = TickerMode.valuesOf(context).enabled;
    if (visible && _covered) {
      unawaited(ref.read(app07HomeControllerProvider.notifier).reloadAfterReturn());
    }
    _covered = !visible;
  }

  Future<void> _handleSession(SessionGate gate) async {
    if (!mounted) return;
    final session = ref.read(sessionCheckProvider.notifier);
    switch (gate) {
      case SessionGate.ok:
        break;
      // E4: không hiện toast
      case SessionGate.pendingDeletion:
        await session.signOut();
        if (mounted) context.go(Routes.app03Login);
      // E5: popup MSG-01-05 ở APP-03
      case SessionGate.locked:
        await session.signOut();
        if (mounted) {
          context.go(
            Routes.app03Login,
            extra: const App03LoginArgs(notice: LoginNotice.accountLocked),
          );
        }
      case SessionGate.consentRequired:
        await _askConsent();
      // A9: thay APP-07 bằng APP-05
      case SessionGate.profileIncomplete:
        context.go(Routes.app05ProfileSetup);
    }
  }

  /// A8: bảng đồng ý MSG-03-13 đè lên trang chủ; đồng ý hoặc đăng xuất.
  Future<void> _askConsent() async {
    final session = ref.read(sessionCheckProvider.notifier);
    final update = session.consentUpdate;
    if (update == null || _consentShowing) return;
    _consentShowing = true;
    final date = formatDayMonthYear(update.updatedAt.toLocal());
    final notice =
        'Điều khoản đã cập nhật ngày $date. '
        'Tóm tắt thay đổi: ${update.changeSummary ?? ''}';
    while (true) {
      if (!mounted) return;
      final agreed = await showConsentSheet(context, update.documents, updateNotice: notice);
      if (!mounted) return;
      if (agreed == null) {
        await session.signOut(callServer: true);
        if (mounted) context.go(Routes.app03Login);
        break;
      }
      try {
        await session.agree(update);
        break;
      } on AppFailure catch (e) {
        showGtToast(ErrorBanner.fromError(e).msg.body, tone: GtTone.warning);
      }
    }
    _consentShowing = false;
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
    // E1 bước 2: gọi lại cả kiểm tra phiên lẫn nội dung
    if (ref.read(sessionCheckProvider).hasError) ref.invalidate(sessionCheckProvider);
    return ref.read(app07HomeControllerProvider.notifier).refresh();
  }

  /// A6: qua hạn chót tuần mà màn hình đang mở thì tự tải lại; máy chủ chưa trả nhiệm vụ mới thì
  /// thử lại sau ít giây.
  void _scheduleWeekRollover(HomeData data) {
    _weekRolloverTimer?.cancel();
    final Duration wait;
    if (data.missionAreaStatus == MissionAreaStatus.weekRollover) {
      wait = const Duration(seconds: 10);
    } else if (data.weekEndsAt case final endsAt?) {
      wait = endsAt.difference(DateTime.now().add(data.clockOffset)) + const Duration(seconds: 1);
    } else {
      return;
    }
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

  // AC-01: mở APP-08.
  Future<void> _openCityPicker(HomeData data) async {
    final pick = await showCityPickerSheet(
      context,
      currentCityId: data.city.id,
      knownNearby: data.nearbyCity,
    );
    if (pick == null || !mounted) return;
    await ref
        .read(app07HomeControllerProvider.notifier)
        .selectCity(pick.id, fromLocation: pick.fromLocation);
  }

  // AC-04 / A2: mở bảng chọn nhóm (APP-46).
  Future<void> _openGroupPicker(HomeData data) async {
    // APP-46 E2: tải lại để thấy ngay nhóm đang chọn nếu vừa bị giải tán
    unawaited(ref.read(app07HomeControllerProvider.notifier).refresh());
    final group = await showGroupPickerSheet(context, selectedGroupId: data.selectedGroupId);
    if (group == null || group.id == data.selectedGroupId || !mounted) return;
    await ref.read(app07HomeControllerProvider.notifier).selectGroup(group);
  }

  /// APP-46 E2: nhóm đang chọn biến mất khỏi danh sách của cùng thành phố.
  Future<void> _checkDissolved(HomeData? before, HomeData after) async {
    final gone = before?.selectedGroupId;
    if (gone == null || before!.city.id != after.city.id) return;
    if (after.groups.any((g) => g.id == gone)) return;
    final next = await ref.read(app07HomeControllerProvider.notifier).leaveDissolvedGroup(gone);
    if (next != null) {
      showGtToast(fillMsgParams(msgBody(MsgCode.MSG_46_01), {'tên nhóm': next.name}));
    }
  }

  @override
  Widget build(BuildContext context) {
    // BR-10, AC-10: bấm lại tab "Trang chủ" thì cuộn lên đầu
    ref.listen(tabReselectProvider, (_, next) {
      if (next.tab == MainTab.thisWeek) _scrollToTop();
    });
    ref.listen(app07HomeControllerProvider, (previous, next) {
      if (next case AsyncData(:final value)) {
        _scheduleWeekRollover(value);
        unawaited(_checkDissolved(previous?.value, value));
      }
    });

    final state = ref.watch(app07HomeControllerProvider);
    final c = context.gt;
    final session = ref.watch(sessionCheckProvider);
    // Dữ liệu chỉ thay khung chờ sau khi kiểm tra phiên trả về ổn (A7 bước 4)
    final passed = session.value == SessionGate.ok;
    final error = session.hasError && !session.isLoading
        ? session.error
        : (state.hasError && !state.isLoading ? state.error : null);

    return SizedBox.expand(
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
                        AsyncValue(:final value?) when error == null && passed => _HomeContent(
                          data: value,
                          onSwitchGroup: () => unawaited(_openGroupPicker(value)),
                          onPickCity: () => unawaited(_openCityPicker(value)),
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
          // Đang đổi thành phố / nhóm: phủ vòng chờ lên dữ liệu hiện tại, chặn bấm
          if (ref.watch(homeSwitchingProvider))
            Positioned.fill(
              child: AbsorbPointer(
                child: ColoredBox(
                  color: c.surfaceCard.withValues(alpha: 0.6),
                  child: const Center(child: GtLoadingDots()),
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
  const _HomeContent({required this.data, required this.onSwitchGroup, required this.onPickCity});

  final HomeData data;
  final VoidCallback onSwitchGroup;
  final VoidCallback onPickCity;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final group = data.selectedGroup;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // A4: đang đứng ở thành phố khác thành phố đang xem
        if (data.nearbyCity case final nearby? when !ref.watch(cityBannerDoneProvider)) ...[
          GtBanner(
            message: fillMsgParams(msgBody(MsgCode.MSG_07_03), {'thành phố': nearby.name}),
            actionLabel: 'Xem',
            onAction: () {
              ref.read(cityBannerDoneProvider.notifier).done('view');
              unawaited(ref.read(app07HomeControllerProvider.notifier).viewNearbyCity(nearby));
            },
            onDismiss: () => ref.read(cityBannerDoneProvider.notifier).done('close'),
          ),
          const SizedBox(height: GtSpace.s3),
        ],
        HomeHeader(
          cityName: data.city.name,
          displayName: data.displayName,
          hasUnread: data.unreadNotifications > 0,
          onCityTap: onPickCity,
          // AC-02: quay về thì lấy lại để chấm đỏ đúng (APP-39 AC-02)
          onBellTap: () => unawaited(
            context.push<void>(Routes.app39Notifications).then((_) {
              if (context.mounted) {
                unawaited(ref.read(app07HomeControllerProvider.notifier).reloadAfterReturn());
              }
            }),
          ),
        ),
        const SizedBox(height: GtSpace.s4),
        if (group != null)
          GroupCard(
            group: group,
            maxMembers: data.maxMembers,
            completedCount: data.completedCount,
            weekPoints: data.weekPoints,
            canSwitch: data.canSwitchGroup,
            // AC-03
            onTap: () => context.push(Routes.app15Group(group.id)),
            onSwitch: onSwitchGroup,
          )
        else
          NoGroupCard(
            cityName: data.city.name,
            pending: data.pendingApproval,
            // AC-07
            onCreate: () => context.push(Routes.app12CreateGroup),
            onJoin: () => context.push(Routes.app14Join),
          ),
        // E6: chưa mở mùa thì chỉ có thông báo ở giữa phần còn lại của màn hình
        if (data.missionAreaStatus == MissionAreaStatus.noSeason)
          GtEmptyState(
            title: msgInfo(MsgCode.MSG_07_06).title,
            description: fillMsgParams(msgBody(MsgCode.MSG_07_06), {'thành phố': data.city.name}),
          )
        else ...[
          const SizedBox(height: GtSpace.s6),
          MissionSectionHeader(weekEndsAt: data.weekEndsAt, clockOffset: data.clockOffset),
          const SizedBox(height: GtSpace.s3),
          MissionList(
            missions: data.missions,
            status: data.missionAreaStatus,
            points: data.missionPoints,
            showCompleted: group != null,
            onMissionTap: (m) {
              ref.read(app07HomeControllerProvider.notifier).trackMissionTap(m);
              // AC-05
              unawaited(context.push(Routes.app09Mission(m.id)));
            },
          ),
        ],
      ],
    );
  }
}
