/// APP-14 Tham gia nhóm – docs/srs/APP-14.md
library;

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/groups/data/groups_api.dart';
import 'package:gotogether/features/groups/domain/group_models.dart';
import 'package:gotogether/features/groups/presentation/controllers/app14_join_controller.dart';
import 'package:gotogether/features/profile/data/profile_api.dart';
import 'package:gotogether/features/system_status/presentation/controllers/system_overlay_controller.dart';
import 'package:material_ui/material_ui.dart';

class App14JoinScreen extends ConsumerStatefulWidget {
  const App14JoinScreen({this.code, super.key});

  /// Mã trong link mời hoặc QR; `null` là chế độ nhập mã (A1).
  final String? code;

  @override
  ConsumerState<App14JoinScreen> createState() => _App14JoinScreenState();
}

class _App14JoinScreenState extends ConsumerState<App14JoinScreen> {
  final _input = TextEditingController();

  bool get _fromLink => widget.code != null;

  App14JoinController get _controller =>
      ref.read(app14JoinControllerProvider(widget.code).notifier);

  @override
  void initState() {
    super.initState();
    // Mục 13: group_join_view kèm nguồn
    ref.read(analyticsTrackerProvider).track('group_join_view', {
      'source': _fromLink ? 'link' : 'code',
    });
    if (_fromLink) WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_find()));
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  // AC-03, bước 5: về màn xuất phát; mở từ link thì về APP-07
  void _close() => context.canPop() ? context.pop() : context.go(Routes.app07Home);

  Future<void> _find() async {
    FocusScope.of(context).unfocus();
    await _handle(await _controller.find(widget.code ?? _input.text));
  }

  // AC-01, A4: đang ở nhóm khác cùng thành phố thì hỏi MSG-14-07 trước
  Future<void> _send(GroupPreview g) async {
    final current = g.currentGroup;
    if (current != null) {
      final info = msgInfo(MsgCode.MSG_14_07);
      final params = {'tên nhóm cũ': current.name, 'Tên nhóm mới': g.name, 'thành phố': g.cityName};
      final ok = await showGtDialog(
        context,
        title: fillMsgParams(info.title, params),
        body: fillMsgParams(info.body, params),
        icon: GtIconName.warning,
        tone: GtTone.warning,
        destructive: true,
        cancelLabel: info.buttonLabels.first,
        confirmLabel: info.buttonLabels.last,
      );
      if (ok != true || !mounted) return;
    }
    await _handle(await _controller.send(leaveGroupId: current?.id));
  }

  Future<void> _handle(JoinOutcome outcome) async {
    if (!mounted) return;
    switch (outcome) {
      case JoinDone():
        if (ref.read(app14JoinControllerProvider(widget.code)).sent) {
          ref
            ..invalidate(myGroupsProvider)
            ..invalidate(meOverviewProvider);
        }
      case JoinAlreadyMember():
        // A2. TODO(KAN-50): mở APP-15 của nhóm khi màn này có route.
        context.go(Routes.app11Groups);
      case JoinAlert(:final title, :final body, :final leave):
        await showGtDialog(
          context,
          title: title,
          body: body,
          icon: GtIconName.warning,
          tone: GtTone.warning,
          confirmLabel: 'Đã hiểu',
        );
        if (leave && mounted) _close();
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = app14JoinControllerProvider(widget.code);
    final state = ref.watch(provider);
    // E5: banner MSG-14-08 (dùng MSG-47-01), không khóa app
    ref.listenErrorBanner(
      provider.select((s) => s.banner),
      onRetry: () async {
        final preview = ref.read(provider).preview;
        await (preview == null ? _find() : _send(preview));
      },
    );
    final c = context.gt;
    final preview = state.preview;

    if (state.sent && preview != null) return _WaitingView(group: preview, onClose: _close);

    return Scaffold(
      backgroundColor: c.surfacePage,
      // Mở từ link thì không có màn trước, vẫn phải có nút quay lại (AC-03)
      appBar: GtAppBar(title: 'Tham gia nhóm', showBack: true, onBack: _close),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(GtSpace.s6, GtSpace.s4, GtSpace.s6, GtSpace.s4),
        child: preview != null
            ? _PreviewCard(group: preview)
            : _fromLink
            // Mở từ link: đang tải thẻ nhóm; lỗi mạng thì để trống, banner có "Thử lại"
            ? (state.busy ? const Center(child: GtLoadingDots()) : const SizedBox.shrink())
            : _codeEntry(state),
      ),
      bottomNavigationBar: _fromLink && preview == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(GtSpace.s6, GtSpace.s3, GtSpace.s6, GtSpace.s4),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (preview == null)
                      // STT 8
                      GtButton(label: 'Tìm nhóm', isLoading: state.busy, onPressed: _find)
                    else ...[
                      // STT 4
                      GtButton(
                        label: 'Gửi yêu cầu tham gia',
                        isLoading: state.busy,
                        onPressed: () => _send(preview),
                      ),
                      // STT 5, A3
                      if (_fromLink)
                        Center(
                          child: GtButton.ghost(label: 'Để sau', onPressed: _close),
                        ),
                    ],
                  ],
                ),
              ),
            ),
    );
  }

  Widget _codeEntry(App14State state) {
    final c = context.gt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Nhập mã nhóm', style: GtTextStyles.displayLg.copyWith(color: c.textPrimary)),
        const SizedBox(height: GtSpace.s2),
        Text(
          'Mã gồm 6 chữ cái và số, bạn nhận từ người trong nhóm.',
          style: GtTextStyles.bodyMd.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: GtSpace.s5),
        // STT 6, 7: tự in hoa, bỏ khoảng trắng
        GtTextField(
          label: 'Mã nhóm',
          controller: _input,
          placeholder: 'Ví dụ: K7M2QP',
          errorText: state.codeError,
          textCapitalization: TextCapitalization.characters,
          textInputAction: TextInputAction.search,
          autocorrect: false,
          inputFormatters: [_CodeFormatter()],
          onChanged: (_) => _controller.onCodeChanged(),
          onSubmitted: (_) => _find(),
        ),
        const SizedBox(height: GtSpace.s4),
        Row(
          children: [
            GtIcon(GtIconName.camera, size: 22, color: c.textSecondary),
            const SizedBox(width: GtSpace.s2),
            Expanded(
              child: Text(
                'Có mã QR? Mở camera điện thoại để quét.',
                style: GtTextStyles.bodySm.copyWith(color: c.textSecondary),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// STT 6: chỉ chữ và số, tối đa 6 ký tự, tự in hoa (BR-01).
class _CodeFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var text = newValue.text.toUpperCase().replaceAll(RegExp('[^A-Z0-9]'), '');
    if (text.length > groupCodeLength) text = text.substring(0, groupCodeLength);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

/// STT 1 tới 3.
class _PreviewCard extends StatelessWidget {
  const _PreviewCard({required this.group});

  final GroupPreview group;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final secondary = GtTextStyles.bodyMd.copyWith(color: c.textSecondary);
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(GtSpace.s6),
          decoration: BoxDecoration(
            color: c.surfaceCard,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: c.borderHairline, width: 1.5),
          ),
          child: Column(
            children: [
              GtGroupAvatar(url: group.avatarUrl, size: 88),
              const SizedBox(height: GtSpace.s4),
              Text(
                group.name,
                textAlign: TextAlign.center,
                style: GtTextStyles.displayMd.copyWith(color: c.textPrimary),
              ),
              Text(
                '${group.memberCount} thành viên, ở ${group.cityName}',
                textAlign: TextAlign.center,
                style: secondary,
              ),
              const SizedBox(height: GtSpace.s3),
              Text.rich(
                TextSpan(
                  text: 'Trưởng nhóm: ',
                  style: secondary,
                  children: [
                    TextSpan(
                      text: group.leaderName,
                      style: TextStyle(color: c.textPrimary, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        const SizedBox(height: GtSpace.s5),
        Text(
          'Vào nhóm để cùng làm nhiệm vụ, sưu tầm tem và đua bảng xếp hạng.',
          textAlign: TextAlign.center,
          style: secondary,
        ),
      ],
    );
  }
}

/// STT 9: màn chờ duyệt MSG-14-09.
class _WaitingView extends StatelessWidget {
  const _WaitingView({required this.group, required this.onClose});

  final GroupPreview group;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final info = msgInfo(MsgCode.MSG_14_09);
    return Scaffold(
      backgroundColor: c.surfacePage,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(GtSpace.s6, GtSpace.s4, GtSpace.s6, GtSpace.s4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: GtEmptyState(
                      illustration: Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(shape: BoxShape.circle, color: c.warningTint),
                        child: Center(
                          child: GtIcon(GtIconName.clock, size: 46, color: c.warningText),
                        ),
                      ),
                      title: info.title,
                      description: msgBody(MsgCode.MSG_14_09, {'tên nhóm': group.name}),
                    ),
                  ),
                ),
              ),
              GtButton(label: info.buttonLabels.single, onPressed: onClose),
            ],
          ),
        ),
      ),
    );
  }
}
