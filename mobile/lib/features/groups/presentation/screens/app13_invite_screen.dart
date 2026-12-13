/// APP-13 Mời thành viên – docs/srs/APP-13.md
library;

import 'dart:async';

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
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

class App13InviteScreen extends ConsumerStatefulWidget {
  const App13InviteScreen({required this.groupId, super.key});

  final int groupId;

  @override
  ConsumerState<App13InviteScreen> createState() => _App13InviteScreenState();
}

class _App13InviteScreenState extends ConsumerState<App13InviteScreen> {
  bool _viewTracked = false;

  String _role(GroupInvite g) => g.leader ? 'leader' : 'member';

  // AC-03, BR-07: về màn xuất phát; mở thẳng bằng link thì về APP-11
  void _done() => context.canPop() ? context.pop() : context.go(Routes.app11Groups);

  // AC-02, A1
  Future<void> _copy(GroupInvite g) async {
    await Clipboard.setData(ClipboardData(text: g.inviteCode));
    ref.read(analyticsTrackerProvider).track('invite_copy');
    showGtToast(msgBody(MsgCode.MSG_13_01, {'mã': g.inviteCode}));
  }

  // AC-01: bảng chia sẻ của điện thoại, link kèm câu mời
  Future<void> _share(BuildContext anchor, GroupInvite g) async {
    // iPad cần vị trí nút để neo bảng chia sẻ
    final box = anchor.findRenderObject() as RenderBox?;
    final result = await SharePlus.instance.share(
      ShareParams(
        text: 'Vào nhóm ${g.name} trên GoTogether để cùng đi chơi mỗi tuần nhé! ${g.inviteLink}',
        sharePositionOrigin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
      ),
    );
    ref.read(analyticsTrackerProvider).track('invite_share', {
      if (result.status == ShareResultStatus.success) 'app': result.raw,
    });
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
                // BR-06: đủ người thì dòng MSG-13-05 thay cho nút chia sẻ
                child: invite.full
                    ? GtBanner(message: msgBody(MsgCode.MSG_13_05), tone: GtTone.warning)
                    : Builder(
                        builder: (anchor) => GtButton(
                          label: 'Chia sẻ link mời', // STT 6
                          onPressed: () => unawaited(_share(anchor, invite)),
                        ),
                      ),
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
      // STT 3
      _QrCard(link: g.inviteLink),
      const SizedBox(height: GtSpace.s4),
      // STT 4, 5
      _CodeRow(code: g.inviteCode, onCopy: () => unawaited(_copy(g))),
      const SizedBox(height: GtSpace.s4),
      Text(
        'Ai có mã, link hoặc QR đều gửi được yêu cầu.\n'
        '${g.leader ? 'Bạn duyệt từng người trong Quản lý nhóm.' : 'Trưởng nhóm duyệt từng người.'}',
        textAlign: TextAlign.center,
        style: GtTextStyles.bodySm.copyWith(color: c.textSecondary),
      ),
    ];
  }
}

/// STT 3: mã QR chứa link mời, logo ở giữa. Luôn nền trắng, chấm đậm để quét được cả ở giao diện
/// tối (mục 11); mức sửa lỗi cao để logo không làm hỏng mã.
class _QrCard extends StatelessWidget {
  const _QrCard({required this.link});

  static const _size = 216.0;

  final String link;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final ink = GtColors.light.textPrimary;
    return Column(
      children: [
        Center(
          child: Container(
            padding: const EdgeInsets.all(GtSpace.s4),
            decoration: BoxDecoration(
              color: GtColors.light.surfaceCard,
              borderRadius: BorderRadius.circular(GtRadius.xl),
              border: Border.all(color: c.borderHairline),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                QrImageView(
                  data: link,
                  size: _size,
                  padding: EdgeInsets.zero,
                  errorCorrectionLevel: QrErrorCorrectLevel.H,
                  eyeStyle: QrEyeStyle(eyeShape: QrEyeShape.square, color: ink),
                  dataModuleStyle: QrDataModuleStyle(
                    dataModuleShape: QrDataModuleShape.square,
                    color: ink,
                  ),
                  semanticsLabel: 'Mã QR mời vào nhóm',
                ),
                Container(
                  padding: const EdgeInsets.all(GtSpace.s1),
                  color: GtColors.light.surfaceCard,
                  child: const GtLogo(size: 36, showWordmark: false),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: GtSpace.s2),
        Text(
          'Quét bằng camera điện thoại',
          style: GtTextStyles.bodySm.copyWith(color: c.textSecondary),
        ),
      ],
    );
  }
}

/// STT 4, 5: mã chữ to, giãn cách để đọc cho nhau, kèm nút sao chép.
class _CodeRow extends StatelessWidget {
  const _CodeRow({required this.code, required this.onCopy});

  final String code;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return Container(
      padding: const EdgeInsets.fromLTRB(GtSpace.s4, GtSpace.s2, GtSpace.s2, GtSpace.s2),
      decoration: BoxDecoration(
        color: c.surfaceCard,
        borderRadius: BorderRadius.circular(GtRadius.lg),
        border: Border.all(color: c.borderHairline),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Mã nhóm', style: GtTextStyles.caption.copyWith(color: c.textSecondary)),
                Text(
                  code,
                  style: GtTextStyles.displayMd.copyWith(color: c.textPrimary, letterSpacing: 6),
                ),
              ],
            ),
          ),
          GtIconButton(icon: GtIconName.copy, tooltip: 'Sao chép mã', onPressed: onCopy),
        ],
      ),
    );
  }
}
