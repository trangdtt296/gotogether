/// APP-16 Quản lý nhóm – docs/srs/APP-16.md
///
/// Voucher và Premium phát triển sau nên các câu xác nhận không nhắc voucher, avatar không viền vàng
/// (BR-13).
library;

import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/error/app_failure.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/network/api_guard.dart';
import 'package:gotogether/core/permissions/app_permissions.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/groups/data/groups_api.dart';
import 'package:gotogether/features/groups/domain/group_models.dart';
import 'package:gotogether/features/groups/presentation/widgets/group_member_row.dart';
import 'package:gotogether/features/groups/presentation/widgets/rename_group_sheet.dart';
import 'package:gotogether/features/onboarding/presentation/controllers/app05_profile_setup_controller.dart'
    show showMsgToast;
import 'package:gotogether/features/profile/data/avatar_picker.dart';
import 'package:gotogether/features/profile/data/profile_api.dart';
import 'package:gotogether/features/system_status/presentation/controllers/system_overlay_controller.dart';
import 'package:material_ui/material_ui.dart';

class App16ManageScreen extends ConsumerStatefulWidget {
  const App16ManageScreen({required this.groupId, super.key});

  final int groupId;

  @override
  ConsumerState<App16ManageScreen> createState() => _App16ManageScreenState();
}

class _App16ManageScreenState extends ConsumerState<App16ManageScreen> {
  bool _viewTracked = false;
  bool _busy = false;

  /// Đang rời màn hình: không tải lại, không báo "không còn trong nhóm".
  bool _leaving = false;

  GroupsApi get _api => ref.read(groupsApiProvider);

  int get _id => widget.groupId;

  static bool _gone(Object error) => error is AppFailure && error.msgCode == MsgCode.MSG_15_01;

  void _track(String event, [Map<String, Object?> params = const {}]) =>
      ref.read(analyticsTrackerProvider).track(event, params);

  Future<void> _reload() =>
      ref.refresh(groupManageProvider(_id).future).then((_) {}, onError: (_) {});

  /// Chạy 1 thao tác: lưu ngay lên máy chủ (luồng chính bước 3). Trả `true` khi thành công.
  Future<bool> _run(Future<void> Function() action, {String? done}) async {
    if (_busy) return false;
    setState(() => _busy = true);
    try {
      await guardApi(action);
      if (done != null) showMsgToast(done);
      return true;
    } on AppFailure catch (f) {
      if (mounted) await _fail(f);
      return false;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _fail(AppFailure f) async {
    switch (f.msgCode) {
      case MsgCode.MSG_15_01:
        await _leaveScreen();
      // MSG-16-11: nhóm đủ người, yêu cầu nằm chờ (BR-10)
      case MsgCode.MSG_16_11:
        await showGtDialog(
          context,
          title: fillMsgParams(msgInfo(MsgCode.MSG_16_11).title, f.params),
          body: msgBody(MsgCode.MSG_16_11, f.params),
          icon: GtIconName.warning,
          tone: GtTone.warning,
          confirmLabel: 'Đã hiểu',
        );
      // V-01, V-03, yêu cầu đã xử lý: báo rồi tải lại (E2)
      case MsgCode.MSG_16_08 || MsgCode.MSG_16_10 || MsgCode.MSG_16_14:
        showMsgToast(f.msgCode!);
        await _reload();
      default:
        // E3: mất mạng thì banner MSG-16-12, không đổi gì
        if (f.kind == FailureKind.network) {
          showGtToast(msgBody(MsgCode.MSG_47_01), tone: GtTone.warning);
          return;
        }
        ErrorBanner.forUnhandled(f);
        await _reload();
    }
  }

  // Bị xóa khỏi nhóm hoặc nhóm đã giải tán
  Future<void> _leaveScreen() async {
    if (_leaving) return;
    _leaving = true;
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

  // Đã rời hoặc giải tán: về APP-11
  void _goGroups() {
    ref
      ..invalidate(myGroupsProvider)
      ..invalidate(meOverviewProvider);
    context.go(Routes.app11Groups);
  }

  Future<bool> _confirm(
    String code, {
    Map<String, Object?> params = const {},
    bool destructive = false,
    GtIconName icon = GtIconName.warning,
  }) async {
    final info = msgInfo(code);
    final ok = await showGtDialog(
      context,
      title: fillMsgParams(info.title, params),
      body: fillMsgParams(info.body, params),
      icon: icon,
      tone: GtTone.warning,
      destructive: destructive,
      cancelLabel: info.buttonLabels.first,
      confirmLabel: info.buttonLabels.last,
    );
    return ok ?? false;
  }

  // AC-01, A1: bảng chọn ảnh như APP-12
  Future<void> _changeAvatar() async {
    final source = await showGtBottomSheet<AvatarSource>(
      context,
      title: 'Ảnh nhóm',
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GtSheetOption(
            label: 'Chụp ảnh',
            icon: GtIconName.camera,
            onTap: () => Navigator.of(context).pop(AvatarSource.camera),
          ),
          GtSheetOption(
            label: 'Chọn từ thư viện',
            icon: GtIconName.image,
            onTap: () => Navigator.of(context).pop(AvatarSource.gallery),
          ),
          GtSheetOption(label: 'Hủy', onTap: () => Navigator.of(context).pop()),
        ],
      ),
    );
    if (source == null || !mounted) return;
    final picked = await ref.read(avatarPickerProvider).pick(source);
    if (!mounted) return;
    switch (picked) {
      case AvatarPickCancelled():
        return;
      case AvatarInvalid():
        showMsgToast(MsgCode.MSG_12_06);
      case AvatarPermissionDenied():
        final open = await _confirm(MsgCode.MSG_12_07, icon: GtIconName.camera);
        if (open) unawaited(ref.read(appPermissionsProvider).openSettings());
      case AvatarPicked(:final jpegBytes):
        final ok = await _run(() async {
          final upload = await _api.uploadGroupAvatar(
            MultipartFile.fromBytes(
              jpegBytes,
              filename: 'group.jpg',
              contentType: DioMediaType('image', 'jpeg'),
            ),
          );
          await _api.changeAvatar(_id, upload);
        }, done: MsgCode.MSG_16_01);
        if (ok) await _reload();
    }
  }

  // AC-02, A2, E1
  Future<void> _rename(GroupManage g) async {
    final saved = await showRenameGroupSheet(context, groupId: g.id, name: g.name);
    if (saved && mounted) {
      showMsgToast(MsgCode.MSG_16_01);
      await _reload();
    }
  }

  // AC-03, STT 7
  Future<void> _memberActions(ManagedMember m) async {
    final action = await showGtBottomSheet<_MemberAction>(
      context,
      title: m.name,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GtSheetOption(
            label: 'Chuyển quyền trưởng nhóm',
            icon: GtIconName.star,
            onTap: () => Navigator.of(context).pop(_MemberAction.transfer),
          ),
          GtSheetOption(
            label: 'Xóa khỏi nhóm',
            icon: GtIconName.trash,
            destructive: true,
            onTap: () => Navigator.of(context).pop(_MemberAction.remove),
          ),
          GtSheetOption(label: 'Hủy', onTap: () => Navigator.of(context).pop()),
        ],
      ),
    );
    if (action == null || !mounted) return;
    final params = {'tên': m.name};
    final bool ok;
    if (action == _MemberAction.transfer) {
      // A3, BR-05
      if (!await _confirm(MsgCode.MSG_16_03, params: params) || !mounted) return;
      ok = await _run(
        () => _api.transferLeader(_id, SuccessorRequest(userId: m.userId)),
        done: MsgCode.MSG_16_01,
      );
      if (ok) _track('group_leader_transfer');
    } else {
      // A4, BR-05
      if (!await _confirm(MsgCode.MSG_16_04, params: params, destructive: true) || !mounted) return;
      ok = await _run(() => _api.removeMember(_id, m.userId), done: MsgCode.MSG_16_01);
      if (ok) _track('group_member_remove');
    }
    if (ok && mounted) await _reload();
  }

  // AC-04, A6
  Future<void> _leave(GroupManage g) async {
    final role = g.leader ? 'leader' : 'member';
    // Người cuối cùng rời là giải tán (BR-07)
    if (g.leader && g.others.isEmpty) return await _dissolve(g);
    int? successor;
    if (g.leader) {
      // MSG-16-07, V-05
      successor = await _pickSuccessor(g.others);
      if (successor == null || !mounted) return;
    } else if (!await _confirm(
          MsgCode.MSG_16_06,
          params: {'tên nhóm': g.name},
          destructive: true,
        ) ||
        !mounted) {
      return;
    }
    _leaving = true;
    final ok = await _run(() => _api.leaveGroup(_id, SuccessorRequest(userId: successor)));
    if (!ok) {
      _leaving = false;
      return;
    }
    _track('group_leave', {'role': role, 'has_successor': successor != null});
    if (successor != null) {
      // AC-09
      final name = g.others.firstWhere((m) => m.userId == successor).name;
      showGtToast(msgBody(MsgCode.MSG_16_13, {'tên': name, 'tên nhóm': g.name}));
    }
    if (mounted) _goGroups();
  }

  Future<int?> _pickSuccessor(List<ManagedMember> others) {
    final info = msgInfo(MsgCode.MSG_16_07);
    int? selected;
    return showDialog<int>(
      context: context,
      barrierColor: context.gt.surfaceScrim,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => GtDialogCard.centered(
          icon: GtIconName.group,
          tone: GtTone.warning,
          title: info.title,
          body: Column(
            children: [
              Text(info.body),
              const SizedBox(height: GtSpace.s3),
              for (final m in others)
                GtRadio<int>(
                  value: m.userId,
                  groupValue: selected,
                  onChanged: (v) => setDialogState(() => selected = v),
                  label: Row(
                    children: [
                      GtAvatar(size: 32, url: m.avatarUrl, name: m.name),
                      const SizedBox(width: GtSpace.s2),
                      Expanded(child: Text(m.name, textAlign: TextAlign.start)),
                    ],
                  ),
                ),
            ],
          ),
          primary: GtButton.destructive(
            label: info.buttonLabels.last,
            onPressed: selected == null ? null : () => Navigator.of(context).pop(selected),
          ),
          secondary: GtButton.secondary(
            label: info.buttonLabels.first,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
      ),
    );
  }

  // AC-05, A5
  Future<void> _dissolve(GroupManage g) async {
    if (!await _confirm(MsgCode.MSG_16_05, destructive: true) || !mounted) return;
    _leaving = true;
    final ok = await _run(() => _api.dissolveGroup(_id));
    if (!ok) {
      _leaving = false;
      return;
    }
    _track('group_disband', {'member_count': g.members.length});
    if (mounted) _goGroups();
  }

  // AC-07, AC-08, A7: không cần popup xác nhận
  Future<void> _decide(JoinRequestItem r, {required bool approve}) async {
    final ok = await _run(
      () => approve ? _api.approveRequest(_id, r.id) : _api.rejectRequest(_id, r.id),
      done: MsgCode.MSG_16_09,
    );
    if (ok && mounted) await _reload();
  }

  @override
  Widget build(BuildContext context) {
    final provider = groupManageProvider(_id);
    ref.listen(provider, (_, next) {
      final error = next.error;
      if (!next.isLoading && error != null && _gone(error)) {
        unawaited(_leaveScreen());
        return;
      }
      final g = next.asData?.value;
      if (g == null || _viewTracked) return;
      _viewTracked = true;
      _track('group_manage_view', {'role': g.leader ? 'leader' : 'member'});
    });
    // V-04: banner chung, không khóa app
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
      // AC-06
      appBar: const GtAppBar(title: 'Quản lý nhóm', showBack: true),
      // STT 5, 6: cố định dưới đáy màn hình
      bottomNavigationBar: group == null
          ? null
          : GtBottomBar(
              child: AbsorbPointer(
                absorbing: _busy,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    GtButton.secondary(label: 'Rời nhóm', onPressed: () => _leave(group)),
                    if (group.leader) ...[
                      const SizedBox(height: GtSpace.s3),
                      GtButton.destructive(
                        label: 'Giải tán nhóm',
                        onPressed: () => _dissolve(group),
                      ),
                    ],
                  ],
                ),
              ),
            ),
      body: AbsorbPointer(
        absorbing: _busy,
        child: RefreshIndicator(
          onRefresh: _reload,
          color: c.action,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(GtSpace.s5, GtSpace.s2, GtSpace.s5, GtSpace.s8),
            children: [
              if (group != null)
                ..._content(group)
              else if (state.isLoading)
                const Padding(
                  padding: EdgeInsets.only(top: GtSpace.s12),
                  child: Center(child: GtLoadingDots()),
                ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _content(GroupManage g) {
    final c = context.gt;
    Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(top: GtSpace.s5, bottom: GtSpace.s2),
      child: Text(text, style: GtTextStyles.labelLg.copyWith(color: c.textPrimary)),
    );
    return [
      // STT 1, 2; BR-01: thành viên thường chỉ xem tên
      heading('Thông tin nhóm'),
      GtCard(
        child: Column(
          children: [
            if (g.leader) ...[
              Row(
                children: [
                  GtGroupAvatar(seed: g.id, url: g.avatarUrl, size: 56),
                  const SizedBox(width: GtSpace.s3),
                  Expanded(
                    child: Text(
                      'Ảnh nhóm',
                      style: GtTextStyles.labelMd.copyWith(color: c.textPrimary),
                    ),
                  ),
                  GtTextLink(label: 'Đổi', onTap: _changeAvatar),
                ],
              ),
              const GtListDivider(indent: 0),
            ],
            InkWell(
              onTap: g.leader ? () => _rename(g) : null,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 56),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Tên nhóm',
                            style: GtTextStyles.caption.copyWith(color: c.textSecondary),
                          ),
                          Text(g.name, style: GtTextStyles.labelMd.copyWith(color: c.textPrimary)),
                        ],
                      ),
                    ),
                    if (g.leader)
                      GtIcon(GtIconName.chevronRight, size: GtSize.iconSm, color: c.textMuted),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      // STT 3, BR-10: chỉ khi có yêu cầu
      if (g.requests.isNotEmpty) ...[
        heading('Yêu cầu chờ duyệt (${g.requests.length})'),
        for (final r in g.requests) ...[
          _RequestCard(
            request: r,
            onApprove: () => _decide(r, approve: true),
            onReject: () => _decide(r, approve: false),
          ),
          const SizedBox(height: GtSpace.s2),
        ],
      ],
      // STT 4
      heading('Thành viên (${g.members.length})'),
      GtCard(
        child: Column(
          children: [
            for (final (i, m) in g.members.indexed) ...[
              if (i > 0) const GtListDivider(),
              GroupMemberRow(
                name: m.name,
                avatarUrl: m.avatarUrl,
                leader: m.leader,
                me: m.me,
                trailing: g.leader && !m.me
                    ? IconButton(
                        onPressed: () => _memberActions(m),
                        tooltip: 'Thao tác với ${m.name}',
                        icon: Text(
                          '•••',
                          style: GtTextStyles.labelLg.copyWith(color: c.textSecondary),
                        ),
                      )
                    : null,
              ),
            ],
          ],
        ),
      ),
    ];
  }
}

enum _MemberAction { transfer, remove }

/// STT 3: một yêu cầu chờ duyệt.
class _RequestCard extends StatelessWidget {
  const _RequestCard({required this.request, required this.onApprove, required this.onReject});

  final JoinRequestItem request;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  static String _ago(DateTime at) {
    final d = DateTime.now().difference(at);
    if (d.inMinutes < 1) return 'Vừa xong';
    if (d.inHours < 1) return '${d.inMinutes} phút trước';
    if (d.inDays < 1) return '${d.inHours} giờ trước';
    return '${d.inDays} ngày trước';
  }

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return GtCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              GtAvatar(size: 40, url: request.avatarUrl, name: request.name),
              const SizedBox(width: GtSpace.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(request.name, style: GtTextStyles.labelMd.copyWith(color: c.textPrimary)),
                    Text(
                      _ago(request.requestedAt),
                      style: GtTextStyles.caption.copyWith(color: c.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (request.wasRemovedBefore) ...[
            const SizedBox(height: GtSpace.s2),
            const Align(
              alignment: Alignment.centerLeft,
              child: GtBadge(
                label: 'Đã từng bị xóa khỏi nhóm',
                icon: GtIconName.warning,
                tone: GtTone.warning,
              ),
            ),
          ],
          const SizedBox(height: GtSpace.s3),
          Row(
            children: [
              Expanded(
                child: GtButton.secondary(label: 'Từ chối', compact: true, onPressed: onReject),
              ),
              const SizedBox(width: GtSpace.s2),
              Expanded(
                child: GtButton(label: 'Duyệt', compact: true, onPressed: onApprove),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
