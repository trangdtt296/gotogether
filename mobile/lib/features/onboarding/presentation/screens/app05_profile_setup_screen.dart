/// APP-05 Tạo hồ sơ – docs/srs/APP-05.md
library;

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/permissions/app_permissions.dart';
import 'package:gotogether/core/time/vn_time.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/onboarding/presentation/controllers/app05_profile_setup_controller.dart';
import 'package:gotogether/features/onboarding/presentation/controllers/onboarding_flow.dart';
import 'package:gotogether/features/onboarding/presentation/widgets/birth_date_picker_sheet.dart';
import 'package:gotogether/features/onboarding/presentation/widgets/onboarding_step_header.dart';
import 'package:gotogether/features/profile/data/avatar_picker.dart';
import 'package:gotogether/features/profile/domain/profile_models.dart';
import 'package:gotogether/features/profile/domain/profile_rules.dart';
import 'package:gotogether/features/system_status/presentation/controllers/system_overlay_controller.dart';
import 'package:material_ui/material_ui.dart';

class App05ProfileSetupScreen extends ConsumerStatefulWidget {
  const App05ProfileSetupScreen({super.key});

  @override
  ConsumerState<App05ProfileSetupScreen> createState() => _App05ProfileSetupScreenState();
}

class _App05ProfileSetupScreenState extends ConsumerState<App05ProfileSetupScreen> {
  final _name = TextEditingController();
  final _nameFocus = FocusNode();
  final Map<ProfileField, GlobalKey> _keys = {for (final f in ProfileField.values) f: GlobalKey()};
  bool _prefilled = false;
  bool _datePickerOpen = false;

  @override
  void initState() {
    super.initState();
    // Mốc bắt đầu luồng làm quen cho sự kiện onboarding_done (APP-06)
    unawaited(Future.microtask(() => ref.read(onboardingFlowProvider.notifier).markStarted()));
  }

  @override
  void dispose() {
    _name.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  App05ProfileSetupController get _controller =>
      ref.read(app05ProfileSetupControllerProvider.notifier);

  // AC-01: mở bảng chọn ảnh (STT 14)
  Future<void> _openPhotoSheet() async {
    FocusScope.of(context).unfocus();
    final hasAvatar = ref.read(app05ProfileSetupControllerProvider).hasAvatar;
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
        // AC-02: xin quyền nếu cần, mở camera / thư viện rồi tải thẳng ảnh lên
        final outcome = await _controller.pickPhoto(
          choice == _PhotoChoice.camera ? AvatarSource.camera : AvatarSource.gallery,
        );
        if (mounted && outcome == PhotoPickOutcome.permissionDenied) {
          await _showPermissionDialog();
        }
      case _PhotoChoice.remove:
        _controller.removePhoto(); // AC-03
    }
  }

  /// E4: MSG-05-09 "Để sau" / "Mở Cài đặt".
  Future<void> _showPermissionDialog() async {
    final info = msgInfo(MsgCode.MSG_05_09);
    final buttons = info.buttonLabels;
    final openSettings = await showGtDialog(
      context,
      title: info.title,
      body: info.body,
      icon: GtIconName.camera,
      tone: GtTone.warning,
      cancelLabel: buttons.first,
      confirmLabel: buttons.last,
    );
    if (openSettings ?? false) {
      unawaited(ref.read(appPermissionsProvider).openSettings());
    }
  }

  // AC-05: ẩn bàn phím, mở bảng chọn ngày (STT 13)
  Future<void> _openDatePicker() async {
    FocusScope.of(context).unfocus();
    setState(() => _datePickerOpen = true);
    final picked = await showBirthDatePickerSheet(
      context,
      today: toVietnamTime(DateTime.now()),
      initial: ref.read(app05ProfileSetupControllerProvider).birthDate,
    );
    if (!mounted) return;
    setState(() => _datePickerOpen = false);
    if (picked != null) _controller.setBirthDate(picked); // AC-06 "Xong"
  }

  // AC-08
  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final effect = await _controller.submit(_name.text);
    if (!mounted) return;
    switch (effect) {
      case ProfileNoEffect():
        break;
      case ProfileFieldError(:final field):
        _scrollTo(field);
      case ProfileUnderage():
        await _showUnderageDialog();
      case ProfileSaved(:final photoFailed):
        // E5: hồ sơ đã lưu không kèm ảnh
        if (photoFailed) showMsgToast(MsgCode.MSG_05_11);
        await _goNext(); // Luồng chính bước 9
      case ProfileAlreadyCompleted():
        await _goNext();
    }
  }

  /// Sang APP-06; A4 (APP-06): đã đủ 3 quyền thì bỏ qua APP-06, hoàn tất luồng làm quen luôn.
  Future<void> _goNext() async {
    final permissions = ref.read(appPermissionsProvider);
    final flow = ref.read(onboardingFlowProvider.notifier);
    if (await permissions.allGranted()) {
      final next = await flow.finish(grantedCount: AppPermission.values.length);
      if (mounted) context.go(next);
      return;
    }
    if (mounted) context.go(Routes.app06Permissions);
  }

  /// E7: MSG-05-13. MVP chỉ có nút "Sửa ngày sinh" (bỏ nhánh "Đúng, ngày sinh này" khóa và xóa tài
  /// khoản – quyết định ngày 05/12/2026, docs/ba-notes.md); đóng popup thì ô ngày sinh giữ viền lỗi.
  Future<void> _showUnderageDialog() async {
    final info = msgInfo(MsgCode.MSG_05_13);
    await showGtDialog(
      context,
      title: info.title,
      body: info.body,
      icon: GtIconName.warning,
      tone: GtTone.danger,
      confirmLabel: info.buttonLabels.first,
    );
    if (mounted) _scrollTo(ProfileField.birthDate);
  }

  /// E1: cuộn tới ô lỗi đầu tiên; ô tên thì đưa con trỏ vào.
  void _scrollTo(ProfileField field) {
    final target = _keys[field]!.currentContext;
    if (target != null) {
      Scrollable.ensureVisible(
        target,
        alignment: 0.2,
        duration: context.gtReduceMotion ? Duration.zero : GtDurations.base,
      );
    }
    if (field == ProfileField.name) _nameFocus.requestFocus();
  }

  void _prefillOnce(App05State state) {
    if (_prefilled || state.loadStatus != ProfileLoadStatus.ready) return;
    _prefilled = true;
    final name = state.prefillName;
    if (name != null && _name.text.isEmpty) _name.text = name; // BR-06, A2
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(app05ProfileSetupControllerProvider);
    // E6: banner chung đầu màn hình (MSG-05-10 dùng MSG-47-01), không khóa app
    ref.listenErrorBanner(
      app05ProfileSetupControllerProvider.select((s) => s.banner),
      onRetry: () async {
        if (ref.read(app05ProfileSetupControllerProvider).loadStatus == ProfileLoadStatus.failed) {
          await _controller.load();
        } else {
          await _submit();
        }
      },
    );
    _prefillOnce(state);
    final c = context.gt;
    final busy = state.isSubmitting;

    return PopScope(
      canPop: false,
      // BR-09, AC-09: không quay về APP-03 / APP-04; Back trên Android thoát app. Bảng đang mở thì
      // hệ thống đóng bảng trước (bảng là route riêng nằm trên màn hình này).
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(SystemNavigator.pop());
      },
      child: Scaffold(
        backgroundColor: c.surfacePage,
        body: SafeArea(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () => FocusScope.of(context).unfocus(),
            child: switch (state.loadStatus) {
              ProfileLoadStatus.loading => const _LoadingBody(),
              ProfileLoadStatus.failed => _FailedBody(onRetry: _controller.load),
              ProfileLoadStatus.ready => _form(state, busy),
            },
          ),
        ),
      ),
    );
  }

  Widget _form(App05State state, bool busy) {
    final c = context.gt;
    final birthDate = state.birthDate;
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(GtSpace.s6, GtSpace.s4, GtSpace.s6, GtSpace.s4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // STT 1–3
                const OnboardingStepHeader(
                  step: 1,
                  title: 'Tạo hồ sơ của bạn',
                  description: 'Bạn bè sẽ thấy tên và ảnh này trong nhóm.',
                ),
                const SizedBox(height: GtSpace.s6),
                // STT 4–5: ảnh đại diện + nút chữ
                _AvatarPicker(state: state, name: _name, onTap: busy ? null : _openPhotoSheet),
                const SizedBox(height: GtSpace.s6),
                // STT 6: Tên hiển thị (AC-04)
                KeyedSubtree(
                  key: _keys[ProfileField.name],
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
                    enabled: !busy,
                    onChanged: (_) => _controller.onNameChanged(),
                  ),
                ),
                const SizedBox(height: GtSpace.s5),
                // STT 7–8: Ngày sinh + ghi chú riêng tư (thay bằng dòng lỗi khi có lỗi)
                KeyedSubtree(
                  key: _keys[ProfileField.birthDate],
                  child: GtPickerField(
                    label: 'Ngày sinh',
                    required: true,
                    value: birthDate == null ? null : formatBirthDate(birthDate),
                    placeholder: 'Ngày / tháng / năm',
                    icon: GtIconName.calendar,
                    active: _datePickerOpen,
                    errorText: state.birthDateError,
                    hint: 'Ngày sinh và giới tính không hiển thị công khai.',
                    onTap: busy ? null : _openDatePicker,
                  ),
                ),
                const SizedBox(height: GtSpace.s5),
                // STT 9: Giới tính (AC-07)
                KeyedSubtree(
                  key: _keys[ProfileField.gender],
                  child: GtChoiceGroup<Gender>(
                    label: 'Giới tính',
                    required: true,
                    choices: [for (final g in Gender.values) GtChoice(value: g, label: g.label)],
                    value: state.gender,
                    errorText: state.genderError,
                    onChanged: busy ? null : _controller.setGender,
                  ),
                ),
                const SizedBox(height: GtSpace.s5),
                // STT 10: Thành phố chính (AC-07, BR-04)
                KeyedSubtree(
                  key: _keys[ProfileField.city],
                  child: GtChoiceGroup<int>(
                    label: 'Thành phố chính',
                    required: true,
                    choices: [
                      for (final city in state.cities) GtChoice(value: city.id, label: city.name),
                    ],
                    value: state.cityId,
                    errorText: state.cityError,
                    onChanged: busy ? null : _controller.setCity,
                  ),
                ),
              ],
            ),
          ),
        ),
        // STT 12: nút chính ghim dưới đáy, luôn bấm được trừ lúc đang lưu
        DecoratedBox(
          decoration: BoxDecoration(
            color: c.surfacePage,
            border: Border(top: BorderSide(color: c.borderHairline)),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(GtSpace.s6, GtSpace.s3, GtSpace.s6, GtSpace.s4),
            child: GtButton(label: 'Tiếp tục', isLoading: busy, onPressed: busy ? null : _submit),
          ),
        ),
      ],
    );
  }
}

enum _PhotoChoice { camera, gallery, remove }

/// STT 4–5: ảnh tròn 96 kèm biểu tượng máy ảnh và nút chữ "Thêm ảnh (không bắt buộc)" / "Đổi ảnh".
/// Đang tải ảnh lên thì phủ vòng xoay nhỏ, không chặn thao tác khác.
class _AvatarPicker extends StatelessWidget {
  const _AvatarPicker({required this.state, required this.name, required this.onTap});

  static const _size = 96.0;

  final App05State state;
  final TextEditingController name;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final hasAvatar = state.hasAvatar;
    return Column(
      children: [
        Semantics(
          button: true,
          label: hasAvatar ? 'Đổi ảnh đại diện' : 'Thêm ảnh đại diện',
          excludeSemantics: true,
          child: GestureDetector(
            onTap: onTap,
            child: SizedBox.square(
              dimension: _size + 8,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Chữ cái đầu đổi theo tên đang gõ (BR-05)
                  ListenableBuilder(
                    listenable: name,
                    builder: (context, _) => GtAvatar(
                      size: _size,
                      bytes: state.photo,
                      url: state.remoteAvatarRemoved ? null : state.remoteAvatarUrl,
                      name:
                          state.photo == null &&
                              (state.remoteAvatarRemoved || state.remoteAvatarUrl == null)
                          ? name.text
                          : null,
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
                        color: c.brandInk,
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
        GtButton.ghost(
          label: hasAvatar ? 'Đổi ảnh' : 'Thêm ảnh (không bắt buộc)',
          onPressed: onTap,
        ),
      ],
    );
  }
}

/// Đang tải dữ liệu ban đầu: khung xương giữ bố cục.
class _LoadingBody extends StatelessWidget {
  const _LoadingBody();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(GtSpace.s6, GtSpace.s4, GtSpace.s6, GtSpace.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OnboardingStepHeader(
            step: 1,
            title: 'Tạo hồ sơ của bạn',
            description: 'Bạn bè sẽ thấy tên và ảnh này trong nhóm.',
          ),
          SizedBox(height: GtSpace.s6),
          Center(child: GtSkeleton(height: 96, width: 96, radius: GtRadius.pill)),
          SizedBox(height: GtSpace.s8),
          GtSkeleton(height: GtSize.fieldMobile),
          SizedBox(height: GtSpace.s5),
          GtSkeleton(height: GtSize.fieldMobile),
          SizedBox(height: GtSpace.s5),
          GtSkeleton(height: GtSize.controlMd),
          SizedBox(height: GtSpace.s5),
          GtSkeleton(height: GtSize.controlMd),
        ],
      ),
    );
  }
}

/// Không tải được dữ liệu ban đầu: banner lỗi chung đã hiện, thêm nút thử lại ngay trên màn hình.
class _FailedBody extends StatelessWidget {
  const _FailedBody({required this.onRetry});

  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(GtSpace.s6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const OnboardingStepHeader(
            step: 1,
            title: 'Tạo hồ sơ của bạn',
            description: 'Bạn bè sẽ thấy tên và ảnh này trong nhóm.',
          ),
          const Spacer(),
          GtButton.secondary(label: 'Thử lại', onPressed: () => unawaited(onRetry())),
          const Spacer(),
        ],
      ),
    );
  }
}
