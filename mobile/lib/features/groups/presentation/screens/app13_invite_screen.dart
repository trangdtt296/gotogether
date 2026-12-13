/// APP-13 Mời thành viên – docs/srs/APP-13.md. Chỉ mời bằng mã nhóm (QĐ-76).
library;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/groups/data/groups_api.dart';
import 'package:gotogether/features/groups/domain/group_models.dart';
import 'package:gotogether/features/system_status/presentation/controllers/system_overlay_controller.dart';
import 'package:material_ui/material_ui.dart';

class App13InviteScreen extends ConsumerStatefulWidget {
  const App13InviteScreen({required this.groupId, super.key});

  final int groupId;

  @override
  ConsumerState<App13InviteScreen> createState() => _App13InviteScreenState();
}

class _App13InviteScreenState extends ConsumerState<App13InviteScreen> {
  bool _viewTracked = false;

  String _role(GroupInvite g) => g.leader ? 'leader' : 'member';

  // AC-03, BR-07: về màn xuất phát; không có màn trước thì về APP-11
  void _done() => context.canPop() ? context.pop() : context.go(Routes.app11Groups);

  // AC-02, A1
  Future<void> _copy(GroupInvite g) async {
    await Clipboard.setData(ClipboardData(text: g.inviteCode));
    ref.read(analyticsTrackerProvider).track('invite_copy');
    showGtToast(msgBody(MsgCode.MSG_13_01, {'mã': g.inviteCode}));
  }

  @override
  Widget build(BuildContext context) {
    final provider = groupInviteProvider(widget.groupId);
    ref.listen(provider, (_, next) {
      final g = next.asData?.value;
      if (g == null || _viewTracked) return;
      _viewTracked = true;
      ref.read(analyticsTrackerProvider).track('invite_view', {'role': _role(g)});
    });
    // E1: banner MSG-13-04 (dùng MSG-47-01), không khóa app
    ref.listenErrorBanner(
      provider.select((s) => s.hasError ? ErrorBanner.fromError(s.error!) : null),
      onRetry: () => ref.refresh(provider.future),
    );
    final state = ref.watch(provider);
    final invite = state.hasError ? null : state.asData?.value;
    final c = context.gt;

    return Scaffold(
      backgroundColor: c.surfacePage,
      appBar: GtAppBar(
        title: 'Mời bạn vào nhóm',
        onBack: _done,
        actions: [GtTextLink(label: 'Xong', onTap: _done)], // STT 1
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(GtSpace.s6, GtSpace.s2, GtSpace.s6, GtSpace.s4),
        // V-01: chưa có mã thì khu mã để rỗng (QĐ-16)
        children: [
          if (invite != null)
            ..._content(invite)
          else if (state.isLoading)
            const Padding(
              padding: EdgeInsets.only(top: GtSpace.s12),
              child: Center(child: GtLoadingDots()),
            ),
        ],
      ),
      bottomNavigationBar: invite == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(GtSpace.s6, GtSpace.s3, GtSpace.s6, GtSpace.s4),
                // BR-06: đủ người thì dòng MSG-13-05 thay cho nút sao chép
                child: invite.full
                    ? GtBanner(message: msgBody(MsgCode.MSG_13_05), tone: GtTone.warning)
                    : GtButton(label: 'Sao chép mã', onPressed: () => _copy(invite)), // STT 5
              ),
            ),
    );
  }

  List<Widget> _content(GroupInvite g) {
    final c = context.gt;
    return [
      // STT 2
      Row(
        children: [
          GtGroupAvatar(url: g.avatarUrl, size: 56),
          const SizedBox(width: GtSpace.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(g.name, style: GtTextStyles.displaySm.copyWith(color: c.textPrimary)),
                Text(
                  '${g.memberCount} thành viên',
                  style: GtTextStyles.bodyMd.copyWith(color: c.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: GtSpace.s5),
      // STT 4
      _CodeCard(code: g.inviteCode),
      const SizedBox(height: GtSpace.s4),
      Text(
        'Gửi mã này cho bạn bè. Họ mở tab Nhóm và bấm “Nhập mã nhóm”.\n'
        '${g.leader ? 'Bạn duyệt từng người trong Quản lý nhóm.' : 'Trưởng nhóm duyệt từng người.'}',
        textAlign: TextAlign.center,
        style: GtTextStyles.bodySm.copyWith(color: c.textSecondary),
      ),
    ];
  }
}

/// STT 4: mã chữ to, giãn cách để đọc cho nhau.
class _CodeCard extends StatelessWidget {
  const _CodeCard({required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: GtSpace.s6, horizontal: GtSpace.s4),
      decoration: BoxDecoration(
        color: c.surfaceCard,
        borderRadius: BorderRadius.circular(GtRadius.lg),
        border: Border.all(color: c.borderHairline),
      ),
      child: Column(
        children: [
          Text('Mã nhóm', style: GtTextStyles.caption.copyWith(color: c.textSecondary)),
          const SizedBox(height: GtSpace.s2),
          SelectableText(
            code,
            textAlign: TextAlign.center,
            style: GtTextStyles.displayXl.copyWith(color: c.textPrimary, letterSpacing: 8),
          ),
        ],
      ),
    );
  }
}
