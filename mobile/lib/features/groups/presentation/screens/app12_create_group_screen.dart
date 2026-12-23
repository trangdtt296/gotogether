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
    final options = state.options;
    final busy = state.isSubmitting;
    // A2: đã có nhóm ở mọi thành phố thì không tạo được, chỉ còn MSG-12-11
    final allTaken = options != null && options.freeCities.isEmpty;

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
        appBar: GtAppBar(title: 'Tạo nhóm', onBack: Navigator.of(context).maybePop),
        body: allTaken
            ? _AllCitiesTaken(error: state.cityError)
            : GestureDetector(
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

/// STT 7: chọn thành phố còn trống.
class _CitySection extends StatelessWidget {
  const _CitySection({required this.state, required this.enabled, required this.onSelect});

  final App12State state;
  final bool enabled;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GtChoiceGroup<int>(
          label: 'Thành phố của nhóm',
          required: true,
          choices: [
            for (final city in state.options!.freeCities)
              GtChoice(value: city.id, label: city.name),
          ],
          value: state.cityId,
          errorText: state.cityError,
          onChanged: enabled ? onSelect : null,
        ),
        const SizedBox(height: GtSpace.s2),
        Text(
          'Chỉ hiện thành phố bạn chưa có nhóm.',
          style: GtTextStyles.bodySm.copyWith(color: c.textSecondary),
        ),
      ],
    );
  }
}

/// STT 8: thông báo MSG-12-11 và nút về APP-11 để rời bớt nhóm.
class _AllCitiesTaken extends StatelessWidget {
  const _AllCitiesTaken({this.error});

  final String? error;

  @override
  Widget build(BuildContext context) {
    final msg = msgInfo(MsgCode.MSG_12_11);
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(GtSpace.s6, GtSpace.s4, GtSpace.s6, GtSpace.s4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GtBanner(title: msg.title, message: msg.body),
            if (error != null) ...[
              const SizedBox(height: GtSpace.s2),
              GtInlineError(message: error!),
            ],
            const SizedBox(height: GtSpace.s4),
            GtButton(
              label: msg.buttonLabels.single,
              onPressed: () => context.go(Routes.app11Groups),
            ),
          ],
        ),
      ),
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
        GtTextLink(label: 'Thêm ảnh nhóm (không bắt buộc)', onTap: onTap),
      ],
    );
  }
}
