/// APP-15 Chi tiết nhóm – docs/srs/APP-15.md
///
/// APP-22, APP-24, APP-25 chưa có nên 3 lối tắt chưa nối route. Avatar viền
/// vàng (BR-05) thuộc Premium, phát triển sau (QĐ-65).
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/error/app_failure.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/groups/data/groups_api.dart';
import 'package:gotogether/features/groups/domain/group_models.dart';
import 'package:gotogether/features/groups/presentation/widgets/group_member_row.dart';
import 'package:gotogether/features/passport/presentation/controllers/app22_passport_controller.dart';
import 'package:gotogether/features/system_status/presentation/controllers/system_overlay_controller.dart';
import 'package:material_ui/material_ui.dart';

class App15GroupScreen extends ConsumerStatefulWidget {
  const App15GroupScreen({required this.groupId, super.key});

  final int groupId;

  @override
  ConsumerState<App15GroupScreen> createState() => _App15GroupScreenState();
}

class _App15GroupScreenState extends ConsumerState<App15GroupScreen> {
  bool _viewTracked = false;

  static bool _gone(Object error) => error is AppFailure && error.msgCode == MsgCode.MSG_15_01;

  void _track(String event, Map<String, Object?> params) =>
      ref.read(analyticsTrackerProvider).track(event, params);

  // AC-05: về màn trước; không có thì về APP-11
  void _back() => context.canPop() ? context.pop() : context.go(Routes.app11Groups);

  // AC-04; lỗi thì banner chung đã báo
  Future<void> _refresh() =>
      ref.refresh(groupDetailProvider(widget.groupId).future).then((_) {}, onError: (_) {});

  // AC-01. Về lại thì tải lại vì tên, thành viên có thể đã đổi.
  Future<void> _manage() async {
    await context.push(Routes.app16Manage(widget.groupId));
    if (mounted) await _refresh();
  }

  // AC-02, AC-03. Về lại thì tải lại vì số thành viên có thể đã đổi.
  Future<void> _invite() async {
    _track('group_shortcut', {'shortcut': 'invite'});
    await context.push(Routes.app13Invite(widget.groupId));
    if (mounted) await _refresh();
  }

  // AC-02: APP-22, APP-24, APP-25 đang là khung tạm (KAN-58, KAN-60, KAN-61)
  void _shortcut(String name) {
    _track('group_shortcut', {'shortcut': name});
    // APP-22 là một tab: chuyển tab, mở ở thành phố của nhóm
    if (name == 'passport') {
      final cityId = ref.read(groupDetailProvider(widget.groupId)).value?.cityId;
      if (cityId != null) ref.read(passportSelectionProvider.notifier).showCity(cityId);
      context.go(Routes.app22Passport);
      return;
    }
    final route = switch (name) {
      'album' => Routes.app24Album(widget.groupId),
      _ => Routes.app25Poster(widget.groupId),
    };
    unawaited(context.push(route));
  }

  // E1: hết là thành viên thì báo rồi về APP-11
  Future<void> _leaveScreen() async {
    ref.invalidate(myGroupsProvider);
    await showGtDialog(
      context,
      title: msgInfo(MsgCode.MSG_15_01).title,
      body: msgBody(MsgCode.MSG_15_01),
      icon: GtIconName.group,
      tone: GtTone.warning,
      confirmLabel: 'Đã hiểu',
    );
    if (mounted) context.go(Routes.app11Groups);
  }

  @override
  Widget build(BuildContext context) {
    final provider = groupDetailProvider(widget.groupId);
    ref.listen(provider, (previous, next) {
      final error = next.error;
      if (!next.isLoading && error != null && _gone(error)) {
        unawaited(_leaveScreen());
        return;
      }
      final g = next.asData?.value;
      if (g == null || next.isLoading) return;
      // APP-14 bước 6: vừa được duyệt vào nhóm
      if (g.justJoined && previous?.asData?.value.justJoined != true) {
        showGtToast(msgBody(MsgCode.MSG_14_01, {'tên nhóm': g.name}));
      }
      if (_viewTracked) return;
      _viewTracked = true;
      _track('group_detail_view', {
        'member_count': g.members.length,
        'role': g.leader ? 'leader' : 'member',
      });
    });
    // E2, V-02: banner chung MSG-47-01 / MSG-47-08, không khóa app
    ref.listenErrorBanner(
      provider.select(
        (s) => s.hasError && !_gone(s.error!) ? ErrorBanner.fromError(s.error!) : null,
      ),
      onRetry: () => ref.refresh(provider.future),
    );

    final state = ref.watch(provider);
    final group = state.hasError ? null : state.asData?.value;
    final c = context.gt;

    return Scaffold(
      appBar: GtAppBar(
        title: '',
        showBack: true,
        onBack: _back,
        actions: [
          // STT 1, AC-01
          GtIconButton(icon: GtIconName.settings, tooltip: 'Cài đặt nhóm', onPressed: _manage),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        color: c.action,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(GtSpace.s6, GtSpace.s2, GtSpace.s6, GtSpace.s8),
          // E2: lỗi thì nội dung để rỗng (QĐ-16)
          children: [
            if (group != null) ..._content(group) else if (state.isLoading) const _Skeleton(),
          ],
        ),
      ),
    );
  }

  List<Widget> _content(GroupDetail g) {
    final c = context.gt;
    return [
      _Header(group: g),
      const SizedBox(height: GtSpace.s5),
      // A1: nhóm chưa đủ người thì thẻ mời thay 3 ô số
      if (g.needsMembers)
        _InviteCard(minMembers: g.minMembers, onInvite: _invite)
      else
        _Stats(group: g),
      const SizedBox(height: GtSpace.s5),
      // STT 4
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Thẻ mời đang hiện đã có nút "Mời bạn", không lặp lại ở lối tắt
          if (!g.needsMembers) _Shortcut(icon: GtIconName.plus, label: 'Mời bạn', onTap: _invite),
          _Shortcut(
            icon: GtIconName.passport,
            label: 'Hộ chiếu',
            onTap: () => _shortcut('passport'),
          ),
          _Shortcut(icon: GtIconName.image, label: 'Album', onTap: () => _shortcut('album')),
          _Shortcut(icon: GtIconName.star, label: 'Poster mùa', onTap: () => _shortcut('poster')),
        ],
      ),
      const SizedBox(height: GtSpace.s6),
      // STT 5, BR-01; BR-02: bấm vào thành viên không làm gì
      Text(
        'Thành viên (${g.members.length})',
        style: GtTextStyles.labelLg.copyWith(color: c.textPrimary),
      ),
      const SizedBox(height: GtSpace.s3),
      GtCard(
        child: Column(
          children: [
            for (final (i, m) in g.members.indexed) ...[
              if (i > 0) const GtListDivider(),
              GroupMemberRow(name: m.name, avatarUrl: m.avatarUrl, leader: m.leader, me: m.me),
            ],
          ],
        ),
      ),
    ];
  }
}

/// STT 2.
class _Header extends StatelessWidget {
  const _Header({required this.group});

  final GroupDetail group;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return Row(
      children: [
        GtGroupAvatar(seed: group.id, url: group.avatarUrl, size: 72),
        const SizedBox(width: GtSpace.s3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(group.name, style: GtTextStyles.displayMd.copyWith(color: c.textPrimary)),
              Text(
                '${group.cityName}, ${group.members.length}/${group.maxMembers} thành viên',
                style: GtTextStyles.bodyMd.copyWith(color: c.textSecondary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// STT 3, BR-04: chỉ để xem. Tên thành phố đã có ở đầu trang nên hạng ghi gọn.
class _Stats extends StatelessWidget {
  const _Stats({required this.group});

  final GroupDetail group;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _Stat(label: 'Tuần này', value: '${group.weekCompletedCount}/3'),
          ),
          const SizedBox(width: GtSpace.s2),
          Expanded(
            child: _Stat(label: 'Điểm mùa', value: '${group.seasonPoints}'),
          ),
          const SizedBox(width: GtSpace.s2),
          Expanded(
            child: _Stat(label: 'Hạng', value: group.rank == null ? '–' : '#${group.rank}'),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.all(GtSpace.s3),
        decoration: BoxDecoration(
          color: c.surfaceCard,
          borderRadius: BorderRadius.circular(GtRadius.md),
          border: Border.all(color: c.borderHairline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: GtTextStyles.caption.copyWith(color: c.textSecondary)),
            Text(value, maxLines: 1, style: GtTextStyles.labelLg.copyWith(color: c.textPrimary)),
          ],
        ),
      ),
    );
  }
}

/// STT 6, A1, AC-03.
class _InviteCard extends StatelessWidget {
  const _InviteCard({required this.minMembers, required this.onInvite});

  final int minMembers;
  final VoidCallback onInvite;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return GtCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Mời thêm ít nhất 1 bạn',
            style: GtTextStyles.labelLg.copyWith(color: c.textPrimary),
          ),
          const SizedBox(height: GtSpace.s1),
          Text(
            'Nhóm cần từ $minMembers người để làm nhiệm vụ.',
            style: GtTextStyles.bodySm.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: GtSpace.s3),
          GtButton(label: 'Mời bạn', compact: true, onPressed: onInvite),
        ],
      ),
    );
  }
}

class _Shortcut extends StatelessWidget {
  const _Shortcut({required this.icon, required this.label, required this.onTap});

  final GtIconName icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return Expanded(
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(GtRadius.md),
          child: Column(
            children: [
              Container(
                width: 56,
                height: 56,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: c.surfaceCard,
                  borderRadius: BorderRadius.circular(GtRadius.md),
                  border: Border.all(color: c.borderHairline),
                ),
                child: GtIcon(icon, color: c.textPrimary),
              ),
              const SizedBox(height: GtSpace.s1),
              Text(
                label,
                textAlign: TextAlign.center,
                style: GtTextStyles.caption.copyWith(color: c.textPrimary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Khung chờ tải, cùng bố cục trang để không nhảy.
class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Đang tải',
      liveRegion: true,
      child: const Column(
        children: [
          GtSkeleton(height: 72, radius: GtRadius.md),
          SizedBox(height: GtSpace.s5),
          GtSkeleton(height: 72, radius: GtRadius.md),
          SizedBox(height: GtSpace.s5),
          GtSkeleton(height: 80, radius: GtRadius.md),
          SizedBox(height: GtSpace.s6),
          GtSkeleton(height: 160, radius: GtRadius.md),
        ],
      ),
    );
  }
}
