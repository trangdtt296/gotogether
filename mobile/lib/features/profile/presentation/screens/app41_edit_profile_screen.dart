/// APP-41 Chỉnh sửa hồ sơ – docs/srs/APP-41.md
///
/// Sửa ảnh, tên, giới tính, thành phố chính (như APP-05). Ngày sinh chỉ đọc (BR-04, QĐ-48).
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/permissions/app_permissions.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/onboarding/presentation/controllers/app05_profile_setup_controller.dart'
    show PhotoPickOutcome, showMsgToast;
import 'package:gotogether/features/profile/data/avatar_picker.dart';
import 'package:gotogether/features/profile/data/profile_api.dart';
import 'package:gotogether/features/profile/domain/profile_models.dart';
import 'package:gotogether/features/profile/domain/profile_rules.dart';
import 'package:gotogether/features/profile/presentation/controllers/app41_edit_profile_controller.dart';
import 'package:gotogether/features/system_status/presentation/controllers/system_overlay_controller.dart';
import 'package:material_ui/material_ui.dart';

class App41EditProfileScreen extends ConsumerStatefulWidget {
  const App41EditProfileScreen({super.key});

  @override
  ConsumerState<App41EditProfileScreen> createState() => _App41EditProfileScreenState();
}

class _App41EditProfileScreenState extends ConsumerState<App41EditProfileScreen> {
  final _name = TextEditingController();
  final _nameFocus = FocusNode();
  final Map<EditProfileField, GlobalKey> _keys = {
    for (final f in EditProfileField.values) f: GlobalKey(),
  };
  bool _prefilled = false;

  @override
  void dispose() {
    _name.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  App41EditProfileController get _controller =>
      ref.read(app41EditProfileControllerProvider.notifier);

  Future<void> _openPhotoSheet() async {
    FocusScope.of(context).unfocus();
    final hasAvatar = ref.read(app41EditProfileControllerProvider).hasAvatar;
    final choice = await showGtBottomSheet<_PhotoChoice>(
      context,
      title: 'Ảnh đại diện',
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GtSheetOption(
            label: 'Chụp ảnh',
            icon: GtIconName.camera,
            onTap: () => Navigator.of(context).pop(_PhotoChoice.camera),
          ),
          GtSheetOption(
            label: 'Chọn từ thư viện',
            icon: GtIconName.image,
            onTap: () => Navigator.of(context).pop(_PhotoChoice.gallery),
          ),
          if (hasAvatar)
            GtSheetOption(
              label: 'Xóa ảnh',
              icon: GtIconName.trash,
              destructive: true,
              onTap: () => Navigator.of(context).pop(_PhotoChoice.remove),
            ),
          GtSheetOption(label: 'Hủy', onTap: () => Navigator.of(context).pop()),
        ],
      ),
    );
    if (!mounted || choice == null) return;
    switch (choice) {
      case _PhotoChoice.camera:
      case _PhotoChoice.gallery:
        final outcome = await _controller.pickPhoto(
          choice == _PhotoChoice.camera ? AvatarSource.camera : AvatarSource.gallery,
        );
        if (mounted && outcome == PhotoPickOutcome.permissionDenied) {
          await _showPermissionDialog();
        }
      case _PhotoChoice.remove:
        _controller.removePhoto();
    }
  }

  /// MSG-05-09 "Để sau" / "Mở Cài đặt" (cùng quy tắc quyền như APP-05).
  Future<void> _showPermissionDialog() async {
    final info = msgInfo(MsgCode.MSG_05_09);
    final openSettings = await showGtDialog(
      context,
      title: info.title,
      body: info.body,
      icon: GtIconName.camera,
      tone: GtTone.warning,
      cancelLabel: info.buttonLabels.first,
      confirmLabel: info.buttonLabels.last,
    );
    if (openSettings ?? false) {
      unawaited(ref.read(appPermissionsProvider).openSettings());
    }
  }

  // AC-01
  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final effect = await _controller.submit(_name.text);
    if (!mounted) return;
    switch (effect) {
      case EditNoEffect():
        break;
      case EditFieldError(:final field):
        _scrollTo(field);
      case EditSaved(:final photoFailed):
        // Về APP-40 kèm toast MSG-41-01; APP-40 tải lại số liệu mới
        ref.invalidate(meOverviewProvider);
        showMsgToast(MsgCode.MSG_41_01);
        // E4: phần chữ đã lưu, ảnh chưa lên được
        if (photoFailed) showMsgToast(MsgCode.MSG_41_05);
        context.pop();
    }
  }

  void _scrollTo(EditProfileField field) {
    final target = _keys[field]!.currentContext;
    if (target != null) {
      Scrollable.ensureVisible(
        target,
        alignment: 0.2,
        duration: context.gtReduceMotion ? Duration.zero : GtDurations.base,
      );
    }
    if (field == EditProfileField.name) _nameFocus.requestFocus();
  }

  /// A1, AC-02: có thay đổi chưa lưu thì hỏi MSG-41-02 ("Ở lại" / "Bỏ").
  Future<void> _confirmLeave() async {
    final info = msgInfo(MsgCode.MSG_41_02);
    final leave = await showGtDialog(
      context,
      title: info.title,
      body: info.body,
      icon: GtIconName.warning,
      tone: GtTone.warning,
      cancelLabel: info.buttonLabels.first,
      confirmLabel: info.buttonLabels.last,
    );
    if ((leave ?? false) && mounted) context.pop();
  }

  void _prefillOnce(App41State state) {
    if (_prefilled || state.loadStatus != EditLoadStatus.ready) return;
    _prefilled = true;
    _name.text = state.initial?.displayName ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(app41EditProfileControllerProvider);
    // E2, E3: banner chung đầu màn hình (MSG-47-01 / MSG-47-08), giữ nguyên nội dung đang sửa
    ref.listenErrorBanner(
      app41EditProfileControllerProvider.select((s) => s.banner),
      onRetry: () async {
        if (ref.read(app41EditProfileControllerProvider).loadStatus == EditLoadStatus.failed) {
          await _controller.load();
        } else {
          await _submit();
        }
      },
    );
    _prefillOnce(state);
    final busy = state.isSubmitting;
    final editable = state.loadStatus == EditLoadStatus.ready && !busy;

    return PopScope(
      canPop: !state.isDirty || state.saved,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_confirmLeave());
      },
      child: Scaffold(
        appBar: GtAppBar(title: 'Chỉnh sửa hồ sơ', onBack: Navigator.of(context).maybePop),
        body: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => FocusScope.of(context).unfocus(),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    GtSpace.s6,
                    GtSpace.s4,
                    GtSpace.s6,
                    GtSpace.s4,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // STT 1: ảnh + "Đổi ảnh"
                      _AvatarPicker(
                        state: state,
                        name: _name,
                        onTap: editable ? _openPhotoSheet : null,
                      ),
                      const SizedBox(height: GtSpace.s6),
                      KeyedSubtree(
                        key: _keys[EditProfileField.name],
                        child: GtTextField(
                          label: 'Tên hiển thị',
                          required: true,
                          controller: _name,
                          focusNode: _nameFocus,
                          placeholder: 'Ví dụ: Minh Anh',
                          errorText: state.nameError,
                          maxLength: displayNameMaxLength,
                          showCounter: true,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.done,
                          enabled: editable,
                          onChanged: _controller.onNameChanged,
                        ),
                      ),
                      const SizedBox(height: GtSpace.s5),
                      // BR-04: ngày sinh chỉ đọc kèm hướng dẫn nhờ hỗ trợ sửa
                      GtPickerField(
                        label: 'Ngày sinh',
                        required: true,
                        value: _birthDateText(state.initial),
                        icon: GtIconName.lock,
                        onTap: null,
                      ),
                      const SizedBox(height: GtSpace.s2),
                      // Tách khỏi ô đã khóa để liên kết không bị mờ
                      GtLinkedText(
                        style: GtTextStyles.bodySm.copyWith(color: context.gt.textSecondary),
                        parts: [
                          const GtTextPart(
                            'Ngày sinh và giới tính không hiển thị công khai. '
                            'Cần sửa ngày sinh? Gửi yêu cầu qua ',
                          ),
                          GtTextPart.link(
                            'Báo cáo sự cố và Hỗ trợ',
                            () => unawaited(context.push(Routes.app43SupportOther)),
                          ),
                          const GtTextPart('.'),
                        ],
                      ),
                      const SizedBox(height: GtSpace.s5),
                      KeyedSubtree(
                        key: _keys[EditProfileField.gender],
                        child: GtChoiceGroup<Gender>(
                          label: 'Giới tính',
                          required: true,
                          choices: [
                            for (final g in Gender.values) GtChoice(value: g, label: g.label),
                          ],
                          value: state.gender,
                          errorText: state.genderError,
                          onChanged: editable ? _controller.setGender : null,
                        ),
                      ),
                      const SizedBox(height: GtSpace.s5),
                      KeyedSubtree(
                        key: _keys[EditProfileField.city],
                        child: GtChoiceGroup<int>(
                          label: 'Thành phố chính',
                          required: true,
                          choices: [
                            for (final city in state.cities)
                              GtChoice(value: city.id, label: city.name),
                          ],
                          value: state.cityId,
                          errorText: state.cityError,
                          onChanged: editable ? _controller.setCity : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // STT 2, BR-02: chỉ bấm được khi có thay đổi
              GtBottomBar(
                child: GtButton(
                  label: 'Lưu thay đổi',
                  isLoading: busy,
                  onPressed: state.canSave ? _submit : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String? _birthDateText(Profile? p) {
    final raw = p?.birthDate;
    final parsed = raw == null ? null : DateTime.tryParse(raw);
    return parsed == null ? null : formatBirthDate(parsed);
  }
}

enum _PhotoChoice { camera, gallery, remove }

/// Ảnh tròn 96 kèm biểu tượng máy ảnh, nút chữ "Đổi ảnh" và dòng MSG-41-05 khi ảnh chưa tải lên được.
class _AvatarPicker extends StatelessWidget {
  const _AvatarPicker({required this.state, required this.name, required this.onTap});

  static const _size = 96.0;

  final App41State state;
  final TextEditingController name;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final remoteUrl = state.remoteAvatarRemoved ? null : state.initial?.avatarUrl;
    return Column(
      children: [
        Semantics(
          button: true,
          label: 'Đổi ảnh đại diện',
          excludeSemantics: true,
          child: GestureDetector(
            onTap: onTap,
            child: SizedBox.square(
              dimension: _size + 8,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  ListenableBuilder(
                    listenable: name,
                    builder: (context, _) => GtAvatar(
                      size: _size,
                      bytes: state.photo,
                      url: remoteUrl,
                      name: state.photo == null && remoteUrl == null ? name.text : null,
                    ),
                  ),
                  if (state.photoUploading)
                    Container(
                      width: _size,
                      height: _size,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: c.surfaceScrim),
                      child: Center(child: GtLoadingDots(color: c.textOnInverse)),
                    ),
                  Positioned(
                    right: 0,
                    bottom: 2,
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: c.surfaceInverse,
                        border: Border.all(color: c.surfacePage, width: 3),
                      ),
                      child: Center(
                        child: GtIcon(GtIconName.camera, size: 16, color: c.textOnInverse),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: GtSpace.s1),
        GtButton.ghost(label: 'Đổi ảnh', onPressed: onTap),
        if (state.photoUploadFailed) ...[
          const SizedBox(height: GtSpace.s1),
          GtInlineError(message: msgBody(MsgCode.MSG_41_05)),
        ],
      ],
    );
  }
}
