/// APP-12 Tạo nhóm – docs/srs/APP-12.md
///
/// Tạo xong chuyển sang APP-13 Mời thành viên của nhóm vừa tạo.
library;

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/permissions/app_permissions.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/groups/data/groups_api.dart';
import 'package:gotogether/features/groups/domain/group_models.dart';
import 'package:gotogether/features/groups/presentation/controllers/app12_create_group_controller.dart';
import 'package:gotogether/features/profile/data/avatar_picker.dart';
import 'package:gotogether/features/profile/data/profile_api.dart';
import 'package:gotogether/features/system_status/presentation/controllers/system_overlay_controller.dart';
import 'package:material_ui/material_ui.dart';

class App12CreateGroupScreen extends ConsumerStatefulWidget {
  const App12CreateGroupScreen({super.key, this.returnToCaller = false});

  /// APP-09 A5: sau APP-13 quay lại màn đã mở, thay vì sang Chi tiết nhóm.
  final bool returnToCaller;

  @override
  ConsumerState<App12CreateGroupScreen> createState() => _App12CreateGroupScreenState();
}

enum _PhotoChoice { camera, gallery, remove }

class _App12CreateGroupScreenState extends ConsumerState<App12CreateGroupScreen> {
  final _name = TextEditingController();
  final _nameFocus = FocusNode();

  @override
  void dispose() {
    _name.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  App12CreateGroupController get _controller =>
      ref.read(app12CreateGroupControllerProvider.notifier);

  // AC-01: bảng chọn ảnh như APP-05
  Future<void> _openPhotoSheet() async {
    FocusScope.of(context).unfocus();
    final hasPhoto = ref.read(app12CreateGroupControllerProvider).photo != null;
    final choice = await showGtBottomSheet<_PhotoChoice>(
      context,
      title: 'Ảnh nhóm',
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
          if (hasPhoto)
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
    if (choice == _PhotoChoice.remove) return _controller.removePhoto();
    final outcome = await _controller.pickPhoto(
      choice == _PhotoChoice.camera ? AvatarSource.camera : AvatarSource.gallery,
    );
    if (mounted && outcome == GroupPhotoOutcome.permissionDenied) {
      // E2: MSG-12-07 "Để sau" / "Mở Cài đặt"
      final open = await _confirm(MsgCode.MSG_12_07, icon: GtIconName.camera);
      if (open) unawaited(ref.read(appPermissionsProvider).openSettings());
    }
  }

  Future<bool> _confirm(
    String code, {
    required GtIconName icon,
    Map<String, Object?> params = const {},
    bool destructive = false,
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

  // AC-06, A2: chọn thành phố đã có nhóm rồi cảnh báo 4 hệ quả (MSG-12-09, BR-09)
  Future<void> _pickOccupiedCity(List<OccupiedCity> occupied) async {
    FocusScope.of(context).unfocus();
    final city = occupied.length == 1
        ? occupied.single
        : await showGtBottomSheet<OccupiedCity>(
            context,
            title: 'Thành phố đã có nhóm',
            builder: (context) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final c in occupied)
                  GtSheetOption(
                    label: '${c.name} · ${c.groupName}',
                    onTap: () => Navigator.of(context).pop(c),
                  ),
              ],
            ),
          );
    if (!mounted || city == null) return;
    final ok = await _confirm(
      MsgCode.MSG_12_09,
      icon: GtIconName.warning,
      params: {'tên nhóm cũ': city.groupName, 'thành phố': city.name},
      destructive: true,
    );
    if (ok) _controller.replaceGroupIn(city);
  }

  // AC-03
  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final groupId = await _controller.submit(_name.text);
    if (!mounted || groupId == null) return;
    ref
      ..invalidate(myGroupsProvider)
      ..invalidate(meOverviewProvider);
    // APP-13 BR-07: APP-15 của nhóm mới thay chỗ màn này, APP-13 nằm trên nó nên bấm "Xong" hoặc
    // quay lại là tới Chi tiết nhóm
    final router = GoRouter.of(context);
    if (widget.returnToCaller) {
      router.pushReplacement(Routes.app13Invite(groupId)).ignore();
      return;
    }
    router.pushReplacement(Routes.app15Group(groupId)).ignore();
    router.push(Routes.app13Invite(groupId)).ignore();
  }

  // AC-04, A1: đã nhập thì hỏi MSG-12-05
  Future<void> _confirmLeave() async {
    final leave = await _confirm(MsgCode.MSG_12_05, icon: GtIconName.warning);
    if (leave && mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(app12CreateGroupControllerProvider);
    // E4: banner chung đầu màn hình, giữ nội dung đã nhập
    ref.listenErrorBanner(
      app12CreateGroupControllerProvider.select((s) => s.banner),
      onRetry: () async {
        if (ref.read(app12CreateGroupControllerProvider).options == null) {
          await _controller.load();
        } else {
          await _submit();
        }
      },
    );
    final c = context.gt;
    final options = state.options;
    final busy = state.isSubmitting;

    return ListenableBuilder(
      listenable: _name,
      builder: (context, child) => PopScope(
        canPop: state.created || (_name.text.trim().isEmpty && state.photo == null),
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) unawaited(_confirmLeave());
        },
        child: child!,
      ),
      child: Scaffold(
        backgroundColor: c.surfacePage,
        appBar: GtAppBar(title: 'Tạo nhóm', onBack: Navigator.of(context).maybePop),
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
                      // STT 2
                      _GroupPhoto(photo: state.photo, onTap: busy ? null : _openPhotoSheet),
                      const SizedBox(height: GtSpace.s6),
                      // STT 7
                      if (options == null)
                        const Center(child: GtLoadingDots())
                      else
                        _CitySection(
                          state: state,
                          enabled: !busy,
                          onSelect: _controller.selectCity,
                          onOccupied: () => _pickOccupiedCity(options.occupiedCities),
                        ),
                      const SizedBox(height: GtSpace.s5),
                      // STT 3, 6
                      GtTextField(
                        label: 'Tên nhóm',
                        required: true,
                        controller: _name,
                        focusNode: _nameFocus,
                        placeholder: 'Ví dụ: Hội đi bộ tối thứ Sáu',
                        errorText: state.nameError,
                        maxLength: groupNameMaxLength,
                        showCounter: true,
                        textCapitalization: TextCapitalization.sentences,
                        textInputAction: TextInputAction.done,
                        enabled: !busy,
                        onChanged: (_) => _controller.onNameChanged(),
                      ),
                      // STT 4
                      if (options != null) ...[
                        const SizedBox(height: GtSpace.s4),
                        GtBanner(
                          message:
                              'Bạn sẽ là trưởng nhóm. Tạo xong, mời bạn bè bằng mã nhóm. '
                              'Mỗi nhóm có từ ${options.minMembers} tới ${options.maxMembers} '
                              'thành viên.',
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              // STT 5: luôn bấm được trừ lúc đang xử lý
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    GtSpace.s6,
                    GtSpace.s3,
                    GtSpace.s6,
                    GtSpace.s4,
                  ),
                  child: GtButton(label: 'Tạo nhóm', isLoading: busy, onPressed: _submit),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// STT 7, 8: chọn thành phố còn trống; hết thành phố trống thì hiện MSG-12-11.
class _CitySection extends StatelessWidget {
  const _CitySection({
    required this.state,
    required this.enabled,
    required this.onSelect,
    required this.onOccupied,
  });

  final App12State state;
  final bool enabled;
  final ValueChanged<int> onSelect;
  final VoidCallback onOccupied;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final options = state.options!;
    final replacing = state.replacing;
    final choices = [
      for (final city in options.freeCities) GtChoice(value: city.id, label: city.name),
      if (replacing != null) GtChoice(value: replacing.id, label: replacing.name),
    ];
    final allTaken = msgInfo(MsgCode.MSG_12_11);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (choices.isEmpty) ...[
          GtBanner(title: allTaken.title, message: allTaken.body),
          const SizedBox(height: GtSpace.s2),
          GtButton.secondary(
            label: allTaken.buttonLabels.single,
            onPressed: () => context.go(Routes.app11Groups),
          ),
          if (state.cityError != null) ...[
            const SizedBox(height: GtSpace.s2),
            GtInlineError(message: state.cityError!),
          ],
        ] else
          GtChoiceGroup<int>(
            label: 'Thành phố của nhóm',
            required: true,
            choices: choices,
            value: state.cityId,
            errorText: state.cityError,
            onChanged: enabled ? onSelect : null,
          ),
        if (replacing != null) ...[
          const SizedBox(height: GtSpace.s2),
          Text(
            'Bạn sẽ rời ${replacing.groupName} khi bấm Tạo nhóm.',
            style: GtTextStyles.bodySm.copyWith(color: c.warningText, fontWeight: FontWeight.w700),
          ),
        ],
        const SizedBox(height: GtSpace.s2),
        if (choices.isNotEmpty && replacing == null)
          Text(
            'Chỉ hiện thành phố bạn chưa có nhóm.',
            style: GtTextStyles.bodySm.copyWith(color: c.textSecondary),
          ),
        if (options.occupiedCities.isNotEmpty)
          Align(
            alignment: Alignment.centerLeft,
            child: GtTextLink(label: 'Thành phố đã có nhóm?', onTap: enabled ? onOccupied : null),
          ),
      ],
    );
  }
}

/// STT 2: ảnh nhóm vuông bo góc kèm biểu tượng máy ảnh.
class _GroupPhoto extends StatelessWidget {
  const _GroupPhoto({required this.photo, required this.onTap});

  static const _size = 96.0;

  final Uint8List? photo;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final bytes = photo;
    return Column(
      children: [
        Semantics(
          button: true,
          label: 'Ảnh nhóm',
          excludeSemantics: true,
          child: GestureDetector(
            onTap: onTap,
            child: SizedBox.square(
              dimension: _size + 8,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: _size,
                    height: _size,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: c.surfaceCard,
                      borderRadius: BorderRadius.circular(_size * 0.3),
                      border: Border.all(color: c.borderHairline, width: 2),
                    ),
                    child: bytes == null
                        ? Center(child: GtIcon(GtIconName.group, size: 40, color: c.textSecondary))
                        : Image.memory(bytes, fit: BoxFit.cover),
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
        GtTextLink(label: 'Thêm ảnh nhóm (không bắt buộc)', onTap: onTap),
      ],
    );
  }
}
