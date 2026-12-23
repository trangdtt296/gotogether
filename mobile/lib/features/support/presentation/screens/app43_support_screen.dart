/// APP-43 Báo cáo sự cố và Hỗ trợ – docs/srs/APP-43.md
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/version/app_version.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/support/data/device_details.dart';
import 'package:gotogether/features/support/data/support_api.dart';
import 'package:gotogether/features/support/domain/support_models.dart';
import 'package:gotogether/features/support/presentation/controllers/app43_support_controller.dart';
import 'package:gotogether/features/support/presentation/widgets/support_photo_row.dart';
import 'package:gotogether/features/system_status/presentation/controllers/system_overlay_controller.dart';
import 'package:material_ui/material_ui.dart';

class App43SupportScreen extends ConsumerStatefulWidget {
  const App43SupportScreen({super.key, this.initialCategory});

  /// Danh mục chọn sẵn khi mở từ APP-41 (BR-04 của APP-41).
  final SupportCategory? initialCategory;

  @override
  ConsumerState<App43SupportScreen> createState() => _App43SupportScreenState();
}

class _App43SupportScreenState extends ConsumerState<App43SupportScreen> {
  final _description = TextEditingController();
  final _descriptionFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _descriptionFocus.addListener(() {
      if (!_descriptionFocus.hasFocus) _controller.onDescriptionLeft(_description.text);
    });
  }

  @override
  void dispose() {
    _description.dispose();
    _descriptionFocus.dispose();
    super.dispose();
  }

  App43SupportProvider get _provider => app43SupportProvider(widget.initialCategory);

  App43Support get _controller => ref.read(_provider.notifier);

  void _close() => context.canPop() ? context.pop() : context.go(Routes.app42Settings);

  // AC-04
  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final result = await _controller.submit(_description.text);
    if (!mounted) return;
    switch (result) {
      case SupportSent():
        ref.invalidate(mySupportReportsProvider);
        showGtToast(msgBody(MsgCode.MSG_43_01));
        _close();
      case SupportLimitReached(:final message):
        final msg = msgInfo(MsgCode.MSG_43_09);
        await showGtDialog(
          context,
          title: msg.title,
          body: message,
          confirmLabel: msg.buttons,
          icon: GtIconName.clock,
        );
      case SupportNotSent():
        break;
    }
  }

  // A2, AC-05: MSG-43-04 "Tiếp tục nhập" / "Bỏ"
  Future<void> _confirmLeave() async {
    final msg = msgInfo(MsgCode.MSG_43_04);
    final leave = await showGtDialog(
      context,
      title: msg.title,
      body: msg.body,
      cancelLabel: msg.buttonLabels.first,
      confirmLabel: msg.buttonLabels.last,
      icon: GtIconName.warning,
      tone: GtTone.warning,
    );
    if ((leave ?? false) && mounted) _close();
  }

  bool _dirty(App43State state) =>
      state.category != widget.initialCategory ||
      state.photos.isNotEmpty ||
      _description.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    // E1, E2: banner chung của APP-47, giữ nguyên nội dung và ảnh
    ref.listenErrorBanner(_provider.select((s) => s.banner), onRetry: _submit);
    final state = ref.watch(_provider);
    final reports = ref.watch(mySupportReportsProvider).value;
    final busy = state.isSubmitting;
    final c = context.gt;

    return ListenableBuilder(
      listenable: _description,
      builder: (context, child) => PopScope(
        canPop: state.sent || (!busy && !_dirty(state)),
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && !busy) unawaited(_confirmLeave());
        },
        child: Scaffold(
          backgroundColor: c.surfaceApp,
          // STT 1
          appBar: GtAppBar(
            title: 'Báo cáo sự cố và Hỗ trợ',
            showBack: true,
            onBack: Navigator.of(context).maybePop,
          ),
          body: child,
          // STT 6: cố định dưới đáy
          bottomNavigationBar: GtBottomBar(
            child: GtButton(
              label: 'Gửi báo cáo',
              isLoading: busy,
              onPressed:
                  busy || state.category == null || !isSupportDescriptionValid(_description.text)
                  ? null
                  : () => unawaited(_submit()),
            ),
          ),
        ),
      ),
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusScope.of(context).unfocus(),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(GtSpace.s5, GtSpace.s3, GtSpace.s5, GtSpace.s5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Đội vận hành sẽ xem và phản hồi qua thông báo trong app.',
                style: GtTextStyles.bodyMd.copyWith(color: c.textSecondary),
              ),
              // STT 7, A3
              if (reports != null && reports.items.isNotEmpty)
                Align(
                  alignment: Alignment.centerLeft,
                  child: GtTextLink(
                    label: 'Báo cáo của tôi (${reports.items.length})',
                    onTap: busy ? null : () => unawaited(context.push(Routes.app43MyReports)),
                  ),
                )
              else
                const SizedBox(height: GtSpace.s4),
              _CategoryField(
                value: state.category,
                errorText: state.categoryError,
                onChanged: busy ? null : _controller.selectCategory,
              ),
              const SizedBox(height: GtSpace.s5),
              // STT 3
              GtTextField(
                label: 'Mô tả chi tiết',
                required: true,
                controller: _description,
                focusNode: _descriptionFocus,
                errorText: state.descriptionError,
                maxLines: 4,
                maxLength: supportDescriptionMax,
                enforceMaxLength: false,
                showCounter: true,
                keyboardType: TextInputType.multiline,
                textCapitalization: TextCapitalization.sentences,
                enabled: !busy,
                onChanged: _controller.onDescriptionChanged,
              ),
              const SizedBox(height: GtSpace.s5),
              SupportPhotoRow(
                photos: state.photos,
                errorText: state.photoError,
                onAdd: busy ? null : () => unawaited(_controller.addPhotos()),
                onRemove: busy ? null : _controller.removePhoto,
              ),
              const SizedBox(height: GtSpace.s5),
              _AttachedInfo(accountCode: reports?.accountCode),
            ],
          ),
        ),
      ),
    );
  }
}

/// STT 2, BR-01, AC-01.
class _CategoryField extends StatelessWidget {
  const _CategoryField({required this.value, required this.errorText, required this.onChanged});

  final SupportCategory? value;
  final String? errorText;
  final ValueChanged<SupportCategory>? onChanged;

  @override
  Widget build(BuildContext context) {
    final error = errorText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const GtFieldLabel('Danh mục vấn đề', required: true),
        const SizedBox(height: GtSpace.s2),
        GtCard(
          padding: const EdgeInsets.symmetric(horizontal: GtSpace.s4, vertical: GtSpace.s1),
          child: Semantics(
            container: true,
            label: 'Danh mục vấn đề',
            child: Column(
              children: [
                for (final (i, category) in SupportCategory.selectable.indexed) ...[
                  if (i > 0) const GtListDivider(indent: 0),
                  GtRadio<SupportCategory>(
                    value: category,
                    groupValue: value,
                    onChanged: onChanged,
                    label: Padding(
                      padding: const EdgeInsets.symmetric(vertical: GtSpace.s2),
                      child: Text(category.label),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (error != null) ...[const SizedBox(height: GtSpace.s2), GtInlineError(message: error)],
      ],
    );
  }
}

/// STT 5, BR-05: cho người dùng biết thông tin tự gửi kèm.
class _AttachedInfo extends ConsumerWidget {
  const _AttachedInfo({required this.accountCode});

  /// `null` khi chưa tải được.
  final String? accountCode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final device = ref.watch(deviceDetailsProvider).value;
    final code = accountCode;
    final parts = [
      'ID tài khoản${code == null ? '' : ' ($code)'}',
      'phiên bản app ${ref.watch(appVersionProvider)}',
      device?.os ?? 'hệ điều hành',
      device?.model ?? 'model máy',
    ];
    return Text(
      'Tự động gửi kèm ${parts.join(', ')}.',
      style: GtTextStyles.caption.copyWith(color: context.gt.textSecondary),
    );
  }
}
