/// APP-29 Gửi đề xuất nhiệm vụ – docs/srs/APP-29.md
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/proposals/domain/place_models.dart';
import 'package:gotogether/features/proposals/domain/proposal_models.dart';
import 'package:gotogether/features/proposals/presentation/controllers/app29_propose_controller.dart';
import 'package:gotogether/features/system_status/presentation/controllers/system_overlay_controller.dart';
import 'package:material_ui/material_ui.dart';

class App29ProposeScreen extends ConsumerStatefulWidget {
  const App29ProposeScreen({super.key, this.proposalId});

  /// A1: đề xuất "Cần bổ sung" đang sửa.
  final int? proposalId;

  @override
  ConsumerState<App29ProposeScreen> createState() => _App29ProposeScreenState();
}

class _App29ProposeScreenState extends ConsumerState<App29ProposeScreen> {
  final _title = TextEditingController();
  final _description = TextEditingController();
  final GlobalKey<State<StatefulWidget>> _titleKey = GlobalKey();
  final GlobalKey<State<StatefulWidget>> _descriptionKey = GlobalKey();
  final GlobalKey<State<StatefulWidget>> _cityKey = GlobalKey();
  final GlobalKey<State<StatefulWidget>> _placeKey = GlobalKey();

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  App29Propose get _controller => ref.read(app29ProposeProvider(widget.proposalId).notifier);

  // E4, V-06: MSG-29-07
  Future<void> _showLimit() async {
    final msg = msgInfo(MsgCode.MSG_29_07);
    await showGtDialog(
      context,
      title: msg.title,
      body: msg.body,
      confirmLabel: msg.buttons,
      icon: GtIconName.clock,
    );
  }

  // AC-01
  Future<void> _pickPlace(App29State state) async {
    final cityId = state.cityId;
    if (cityId == null) return;
    FocusScope.of(context).unfocus();
    final choice = await context.push<PlaceChoice>(
      Routes.app30PlacePicker(cityId),
      extra: state.place,
    );
    if (mounted && choice != null) _controller.setPlace(choice);
  }

  // AC-02
  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final result = await _controller.submit(_title.text, _description.text);
    if (!mounted) return;
    switch (result) {
      case ProposalSubmitResult.sent:
        // MSG-29-05; gửi lại thì MSG-31-03 (APP-31). Rồi về APP-31.
        showGtToast(msgBody(widget.proposalId == null ? MsgCode.MSG_29_05 : MsgCode.MSG_31_03));
        // APP-44 nhận true thì quay tiếp về APP-31
        context.canPop() ? context.pop(true) : context.go(Routes.app31Proposals);
      case ProposalSubmitResult.invalid:
        _scrollToError();
      case ProposalSubmitResult.limitReached:
        await _showLimit();
      case ProposalSubmitResult.failed:
        break;
    }
  }

  // E1: cuộn tới ô lỗi đầu tiên
  void _scrollToError() {
    final state = ref.read(app29ProposeProvider(widget.proposalId));
    final key = state.titleError != null
        ? _titleKey
        : state.descriptionError != null
        ? _descriptionKey
        : state.cityError != null
        ? _cityKey
        : _placeKey;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = key.currentContext;
      if (target != null) {
        Scrollable.ensureVisible(target, duration: GtDurations.micro, alignment: 0.1).ignore();
      }
    });
  }

  // AC-03: MSG-29-06 "Ở lại" / "Bỏ"
  Future<void> _confirmLeave() async {
    final msg = msgInfo(MsgCode.MSG_29_06);
    final leave = await showGtDialog(
      context,
      title: msg.title,
      body: msg.body,
      cancelLabel: msg.buttonLabels.first,
      confirmLabel: msg.buttonLabels.last,
      icon: GtIconName.warning,
      tone: GtTone.warning,
    );
    if ((leave ?? false) && mounted) context.pop();
  }

  bool _dirty(App29State state) {
    final draft = state.form?.draft;
    return state.touched ||
        _title.text.trim() != (draft?.title ?? '') ||
        _description.text.trim() != (draft?.description ?? '');
  }

  @override
  Widget build(BuildContext context) {
    final provider = app29ProposeProvider(widget.proposalId);
    ref
      // E2, E3: banner chung, giữ nguyên nội dung
      ..listenErrorBanner(
        provider.select((s) => s.banner),
        onRetry: () async {
          if (ref.read(provider).form == null || ref.read(provider).cities.isEmpty) {
            await _controller.load();
          } else {
            await _submit();
          }
        },
      )
      ..listen(provider.select((s) => s.form), (previous, form) {
        if (previous != null || form == null) return;
        final draft = form.draft;
        if (draft != null) {
          _title.text = draft.title;
          _description.text = draft.description;
        } else if (form.limitReached) {
          unawaited(_showLimit());
        }
      });
    final state = ref.watch(provider);
    final form = state.form;
    final editing = widget.proposalId != null;
    final blocked = form?.limitReached ?? false;
    final busy = state.isSubmitting;
    final city = state.cities.where((o) => o.id == state.cityId).firstOrNull;
    final note = form?.draft?.reviewerNote;
    final c = context.gt;

    return ListenableBuilder(
      listenable: Listenable.merge([_title, _description]),
      builder: (context, child) => PopScope(
        canPop: state.sent || !_dirty(state),
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) unawaited(_confirmLeave());
        },
        child: Scaffold(
          backgroundColor: c.surfaceApp,
          appBar: GtAppBar(
            title: editing ? 'Sửa đề xuất' : 'Đề xuất nhiệm vụ',
            showBack: true,
            onBack: Navigator.of(context).maybePop,
          ),
          body: child,
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(GtSpace.s5, GtSpace.s2, GtSpace.s5, GtSpace.s3),
              // STT 8
              child: GtButton(
                label: editing ? 'Gửi lại' : 'Gửi đề xuất',
                isLoading: busy,
                onPressed: form == null || blocked || city == null || busy
                    ? null
                    : () => unawaited(_submit()),
              ),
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
              // STT 1; khi sửa thay bằng ghi chú của admin (STT 10)
              if (editing) ...[
                if (note != null && note.isNotEmpty) GtBanner(message: 'Admin: $note'),
              ] else if (form != null)
                GtBanner(
                  message:
                      'Có 5 đề xuất được duyệt sẽ nhận huy hiệu “Người dẫn đường”. '
                      'Mỗi tuần gửi tối đa ${form.weeklyLimit} đề xuất.',
                ),
              const SizedBox(height: GtSpace.s4),
              GtTextField(
                key: _titleKey,
                label: 'Tên nhiệm vụ',
                required: true,
                controller: _title,
                errorText: state.titleError,
                maxLength: proposalTitleMax,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                enabled: !busy,
                onChanged: (_) => _controller.onTitleChanged(),
              ),
              const SizedBox(height: GtSpace.s4),
              GtTextField(
                key: _descriptionKey,
                label: 'Mô tả',
                required: true,
                controller: _description,
                errorText: state.descriptionError,
                maxLines: 4,
                maxLength: proposalDescriptionMax,
                showCounter: true,
                keyboardType: TextInputType.multiline,
                textCapitalization: TextCapitalization.sentences,
                enabled: !busy,
                onChanged: (_) => _controller.onDescriptionChanged(),
              ),
              const SizedBox(height: GtSpace.s4),
              _CityField(
                key: _cityKey,
                state: state,
                name: city?.name,
                enabled: !busy,
                onSelected: _controller.selectCity,
              ),
              const SizedBox(height: GtSpace.s4),
              GtPickerField(
                key: _placeKey,
                label: 'Địa điểm',
                required: true,
                placeholder: 'Chưa chọn',
                value: switch (state.place) {
                  null => null,
                  FreePlaceChoice() => 'Tự do trong thành phố',
                  PinnedPlaceChoice(:final name) => name,
                },
                errorText: state.placeError,
                icon: GtIconName.pin,
                onTap: busy || city == null ? null : () => unawaited(_pickPlace(state)),
              ),
              const SizedBox(height: GtSpace.s5),
              _Difficulty(
                value: state.difficulty,
                onToggle: busy ? null : _controller.toggleDifficulty,
              ),
              const SizedBox(height: GtSpace.s4),
              // STT 7, BR-04
              MergeSemantics(
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Hiện tên tôi trên nhiệm vụ',
                        style: GtTextStyles.bodyMd.copyWith(color: c.textPrimary),
                      ),
                    ),
                    GtSwitch(
                      value: state.showName,
                      onChanged: busy ? null : (v) => _controller.setShowName(value: v),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// STT 4. E6: chưa tải được danh sách thì khóa ô.
class _CityField extends StatelessWidget {
  const _CityField({
    required this.state,
    required this.name,
    required this.enabled,
    required this.onSelected,
    super.key,
  });

  final App29State state;
  final String? name;
  final bool enabled;
  final ValueChanged<int> onSelected;

  Future<void> _open(BuildContext context) async {
    FocusScope.of(context).unfocus();
    final id = await showGtBottomSheet<int>(
      context,
      title: 'Thành phố',
      builder: (sheet) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final city in state.cities)
            GtSheetOption(label: city.name, onTap: () => Navigator.of(sheet).pop(city.id)),
        ],
      ),
    );
    if (id != null) onSelected(id);
  }

  @override
  Widget build(BuildContext context) => GtPickerField(
    label: 'Thành phố',
    required: true,
    value: name,
    placeholder: state.loading ? 'Đang tải…' : 'Chưa tải được danh sách thành phố',
    errorText: state.cityError,
    icon: GtIconName.chevronRight,
    onTap: enabled && state.cities.isNotEmpty ? () => unawaited(_open(context)) : null,
  );
}

/// STT 6: ô không bắt buộc, luôn hiện sẵn.
class _Difficulty extends StatelessWidget {
  const _Difficulty({required this.value, required this.onToggle});

  final ProposalDifficulty? value;
  final ValueChanged<ProposalDifficulty>? onToggle;

  @override
  Widget build(BuildContext context) {
    final toggle = onToggle;
    return GtChoiceGroup<ProposalDifficulty>(
      label: 'Độ khó gợi ý (không bắt buộc)',
      value: value,
      onChanged: toggle,
      choices: const [
        GtChoice(value: ProposalDifficulty.easy, label: 'Dễ'),
        GtChoice(value: ProposalDifficulty.medium, label: 'Vừa'),
        GtChoice(value: ProposalDifficulty.hard, label: 'Khó'),
      ],
    );
  }
}
