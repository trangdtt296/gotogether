/// APP-11 Nhóm của tôi (tab "Nhóm") – docs/srs/APP-11.md
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/app/shell/main_tab_shell.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/error/app_failure.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/network/api_guard.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/groups/data/groups_api.dart';
import 'package:gotogether/features/groups/domain/group_models.dart';
import 'package:gotogether/features/groups/presentation/widgets/my_group_card.dart';
import 'package:gotogether/features/system_status/presentation/controllers/system_overlay_controller.dart';
import 'package:material_ui/material_ui.dart';

class App11GroupsScreen extends ConsumerStatefulWidget {
  const App11GroupsScreen({super.key});

  @override
  ConsumerState<App11GroupsScreen> createState() => _App11GroupsScreenState();
}

class _App11GroupsScreenState extends ConsumerState<App11GroupsScreen> {
  final _scroll = ScrollController();
  bool _viewTracked = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  // AC-04, A3: kéo xuống để tải lại; lỗi thì banner chung đã báo
  Future<void> _refresh() => ref.refresh(myGroupsProvider.future).then((_) {}, onError: (_) {});

  // AC-05: bấm lại tab "Nhóm" thì cuộn lên đầu
  void _scrollToTop() {
    if (!_scroll.hasClients) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _scroll.jumpTo(0);
    } else {
      _scroll.animateTo(0, duration: GtDurations.slow, curve: GtEasing.standard);
    }
  }

  // AC-03
  void _openGroup(MyGroup group) {
    ref.read(analyticsTrackerProvider).track('group_open', {
      'group_id': group.id,
      'role': group.leader ? 'leader' : 'member',
    });
    unawaited(context.push(Routes.app15Group(group.id)));
  }

  // AC-01, AC-02: bảng chọn mở từ nút góc trên
  Future<void> _addGroup() async {
    final route = await showGtBottomSheet<String>(
      context,
      title: 'Thêm nhóm',
      builder: (context) {
        final c = context.gt;
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.only(bottom: GtSpace.s4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GtListTile(
                  title: 'Tạo nhóm',
                  subtitle: 'Lập nhóm mới rồi mời bạn bè',
                  leading: GtIconTile(
                    icon: GtIconName.groupAdd,
                    color: c.actionText,
                    background: c.actionTint,
                  ),
                  trailing: const SizedBox.shrink(),
                  onTap: () => Navigator.of(context).pop(Routes.app12CreateGroup),
                ),
                const GtListDivider(indent: GtSpace.s4, endIndent: GtSpace.s4),
                GtListTile(
                  title: 'Nhập mã nhóm',
                  subtitle: 'Vào nhóm bạn được mời',
                  leading: GtIconTile(
                    icon: GtIconName.ticket,
                    color: c.infoText,
                    background: c.infoTint,
                  ),
                  trailing: const SizedBox.shrink(),
                  onTap: () => Navigator.of(context).pop(Routes.app14Join),
                ),
              ],
            ),
          ),
        );
      },
    );
    if (!mounted || route == null) return;
    if (route == Routes.app12CreateGroup && await _allCitiesTaken()) return;
    if (mounted) unawaited(context.push(route));
  }

  /// APP-12 A2: đã có nhóm ở mọi thành phố thì chỉ hiện toast MSG-12-11, không mở màn Tạo nhóm.
  /// Không tải được thì vẫn mở, APP-12 tự báo lỗi.
  Future<bool> _allCitiesTaken() async {
    try {
      final options = await guardApi(ref.read(groupsApiProvider).getCreateOptions);
      if (options.freeCities.isNotEmpty) return false;
    } on AppFailure {
      return false;
    }
    final msg = msgInfo(MsgCode.MSG_12_11);
    // Câu dài (3 ý) nên để 6 giây thay cho 3 giây mặc định
    showGtToast(
      '${msg.title}. ${msg.body}',
      tone: GtTone.warning,
      duration: const Duration(seconds: 6),
    );
    return true;
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(tabReselectProvider, (_, next) {
      if (next.tab == MainTab.groups) _scrollToTop();
    });
    // Mục 11: groups_view khi mở APP-11, kèm số nhóm (ghi khi có dữ liệu)
    ref.listen(myGroupsProvider, (_, next) {
      final data = next.asData?.value;
      if (data == null || _viewTracked) return;
      _viewTracked = true;
      ref.read(analyticsTrackerProvider).track('groups_view', {'group_count': data.groups.length});
    });
    // V-01, E1, E2: banner chung MSG-47-01 / MSG-47-08, không khóa app
    ref.listenErrorBanner(
      myGroupsProvider.select((s) => s.hasError ? ErrorBanner.fromError(s.error!) : null),
      onRetry: () => ref.refresh(myGroupsProvider.future),
    );

    final state = ref.watch(myGroupsProvider);
    final data = state.hasError ? null : state.asData?.value;
    final c = context.gt;
    final empty = data != null && data.groups.isEmpty && data.pendingRequests.isEmpty;

    return Scaffold(
      appBar: GtAppBar(
        title: 'Nhóm của tôi',
        showBack: false,
        actions: [
          // STT 2, 3: chưa có nhóm thì 2 nút to nằm giữa màn hình, không cần nút góc trên
          if (!empty)
            GtIconButton(icon: GtIconName.groupAdd, tooltip: 'Thêm nhóm', onPressed: _addGroup),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        color: c.action,
        child: ListView(
          controller: _scroll,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(GtSpace.s5, GtSpace.s3, GtSpace.s5, GtSpace.s8),
          children: [
            // A1, STT 7: trạng thái trống đặt 2 nút dưới lời hướng dẫn
            if (empty)
              GtEmptyState(
                title: 'Bạn chưa có nhóm nào',
                description:
                    'Tạo nhóm rồi gửi mã cho bạn bè, hoặc nhập mã nhóm bạn được mời. Mỗi nhóm '
                    'có từ ${data.minMembers} tới ${data.maxMembers} thành viên, mỗi thành phố '
                    'bạn ở 1 nhóm.',
                primaryAction: const _GroupActions(),
              )
            else ...[
              // APP-14 bước 5 (GT-038): yêu cầu đã gửi, chờ trưởng nhóm duyệt
              if (data != null)
                for (final r in data.pendingRequests) ...[
                  _PendingCard(request: r),
                  const SizedBox(height: GtSpace.s3),
                ],
              if (data != null)
                for (final g in data.groups) ...[
                  MyGroupCard(group: g, onTap: () => _openGroup(g)),
                  const SizedBox(height: GtSpace.s3),
                ]
              // E1, E2: lỗi thì danh sách để rỗng (QĐ-15, QĐ-16)
              else if (state.isLoading)
                const MyGroupsSkeleton(),
            ],
          ],
        ),
      ),
    );
  }
}

/// STT 2, 3 ở trạng thái trống: "Tạo nhóm" và "Nhập mã nhóm".
class _GroupActions extends StatelessWidget {
  const _GroupActions();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: GtButton(
            label: 'Tạo nhóm',
            icon: GtIconName.plus,
            compact: true,
            onPressed: () => context.push(Routes.app12CreateGroup), // AC-01
          ),
        ),
        const SizedBox(width: GtSpace.s2),
        Expanded(
          child: GtButton.secondary(
            label: 'Nhập mã nhóm',
            compact: true,
            onPressed: () => context.push(Routes.app14Join), // AC-02
          ),
        ),
      ],
    );
  }
}

class _PendingCard extends StatelessWidget {
  const _PendingCard({required this.request});

  final PendingRequest request;

  @override
  Widget build(BuildContext context) => GtBanner(
    title: '${request.groupName} · ${request.cityName}',
    message: 'Đang chờ trưởng nhóm duyệt',
    tone: GtTone.warning,
  );
}
