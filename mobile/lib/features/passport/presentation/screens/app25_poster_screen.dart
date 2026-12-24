/// APP-25 Poster cuối mùa – docs/srs/APP-25.md
///
/// MVP (BR-09, QĐ-65): chỉ có các mẫu mức Cơ bản do admin bật (ADM-20), không hiện mẫu Premium bị khóa.
/// Chưa làm: tem hiếm.
library;

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/permissions/app_permissions.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/passport/data/photo_saver.dart';
import 'package:gotogether/features/passport/domain/poster_models.dart';
import 'package:gotogether/features/passport/presentation/controllers/app25_poster_controller.dart';
import 'package:gotogether/features/passport/presentation/widgets/poster_canvas.dart';
import 'package:gotogether/features/system_status/presentation/controllers/system_overlay_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:share_plus/share_plus.dart';

part 'app25_poster_screen.g.dart';

/// Mở bảng chia sẻ của hệ điều hành với ảnh poster (AC-07). Test override được.
@Riverpod(keepAlive: true)
Future<void> Function(Uint8List png) posterSharer(Ref ref) => (png) async {
  final file = File(
    '${Directory.systemTemp.path}/gotogether_poster_${DateTime.now().millisecondsSinceEpoch}.png',
  );
  await file.writeAsBytes(png);
  try {
    await SharePlus.instance.share(ShareParams(files: [XFile(file.path, mimeType: 'image/png')]));
  } finally {
    unawaited(file.delete().catchError((Object _) => file));
  }
};

class App25PosterScreen extends ConsumerStatefulWidget {
  const App25PosterScreen({super.key, required this.cityId, this.seasonId});

  final int cityId;
  final int? seasonId;

  @override
  ConsumerState<App25PosterScreen> createState() => _App25PosterScreenState();
}

class _App25PosterScreenState extends ConsumerState<App25PosterScreen> {
  final GlobalKey _posterKey = GlobalKey();
  bool _busy = false;

  App25PosterProvider get _provider => app25PosterProvider(widget.cityId, widget.seasonId);

  void _back() => context.canPop() ? context.pop() : context.go(Routes.app22Passport);

  /// Ảnh theo thứ tự các ô của khổ đang dùng; null là chưa tải xong hoặc thiếu ảnh (E1).
  List<Uint8List?> _photos(PosterData data, PosterAspect aspect) {
    final ids = data.idsFor(aspect);
    return [
      for (var i = 0; i < aspect.photoCount; i++)
        if (i < ids.length) ref.watch(app25PhotoProvider(ids[i])).value else null,
    ];
  }

  ImageProvider? _background(PosterData data) {
    final url = data.template?.backgroundUrl(data.aspect);
    return url == null ? null : ref.read(posterBackgroundProvider)(url);
  }

  /// Dựng ảnh tĩnh đủ nét cho Story (APP-25 NFR): thiết kế 360 px, nhân 3 là 1080 px.
  Future<Uint8List> _render(PosterData data) async {
    // Chờ đủ ảnh trước khi chụp để poster không thiếu ảnh
    for (final id in data.idsFor(data.aspect)) {
      await ref.read(app25PhotoProvider(id).future);
    }
    if (!mounted) throw StateError('đã rời màn');
    if (_background(data) case final background?) {
      // Ảnh nền tải lỗi thì báo MSG-25-03, không xuất poster thiếu nền
      Object? failure;
      await precacheImage(background, context, onError: (e, _) => failure = e);
      if (failure != null) throw StateError('không tải được ảnh nền');
      await WidgetsBinding.instance.endOfFrame;
    }
    final boundary = _posterKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) throw StateError('poster chưa dựng');
    final image = await boundary.toImage(pixelRatio: 3);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    if (bytes == null) throw StateError('không tạo được ảnh');
    return bytes.buffer.asUint8List();
  }

  // E2: tạo ảnh lỗi thì popup MSG-25-03, "Thử lại" tạo lại
  Future<void> _exportFailed(PosterData data, Future<void> Function(PosterData) retry) async {
    // Mở khóa nút trước để "Thử lại" chạy được
    setState(() => _busy = false);
    final msg = msgInfo(MsgCode.MSG_25_03);
    final again = await showGtDialog(
      context,
      title: msg.title,
      body: msg.body,
      confirmLabel: msg.buttons,
      icon: GtIconName.image,
      tone: GtTone.danger,
    );
    if ((again ?? false) && mounted) await retry(data);
  }

  void _trackExport(PosterData data, String action) {
    ref.read(analyticsTrackerProvider).track('poster_export', {
      'aspect': data.aspect.label,
      'template': data.template?.name,
      'action': action,
    });
  }

  // AC-06
  Future<void> _download(PosterData data) async {
    if (_busy) return;
    setState(() => _busy = true);
    final logoColor = context.gt.brandCream;
    try {
      final png = await _render(data);
      final result = await ref
          .read(photoSaverProvider)
          .save(png, logoColor: logoColor, withLogo: false);
      if (!mounted) return;
      switch (result) {
        case SaveResult.saved:
          _trackExport(data, 'download');
          showGtToast(msgBody(MsgCode.MSG_25_01));
        case SaveResult.denied:
          final msg = msgInfo(MsgCode.MSG_23_03);
          final buttons = msg.buttonLabels; // [Để sau, Mở Cài đặt]
          final open = await showGtDialog(
            context,
            title: msg.title,
            body: msg.body,
            confirmLabel: buttons.last,
            cancelLabel: buttons.first,
            icon: GtIconName.image,
          );
          if (open ?? false) await ref.read(appPermissionsProvider).openSettings();
        case SaveResult.failed:
          await _exportFailed(data, _download);
      }
    } on Object {
      if (mounted) await _exportFailed(data, _download);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  // AC-07
  Future<void> _share(PosterData data) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final png = await _render(data);
      await ref.read(posterSharerProvider)(png);
      _trackExport(data, 'share');
    } on Object {
      if (mounted) await _exportFailed(data, _share);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  // AC-03, A2
  Future<void> _pickPhotos(PosterData data) async {
    final aspect = data.aspect;
    // E1: mùa có ít ảnh hơn số ô thì phải chọn hết số ảnh có
    final need = aspect.photoCount < data.photos.length ? aspect.photoCount : data.photos.length;
    final current = data.idsFor(aspect);
    final result = await showGtBottomSheet<_PickResult>(
      context,
      title: 'Chọn ảnh cho poster',
      builder: (sheet) => _PickSheet(photos: data.photos, need: need, initial: current),
    );
    if (result == null || !mounted) return;
    // AC-05: "Xong" áp dụng ảnh và thứ tự đã chọn; "Tự chọn lại" quay về ảnh app tự chọn
    await ref.read(_provider.notifier).setSelection(result.auto ? null : result.ids);
  }

  @override
  Widget build(BuildContext context) {
    final poster = ref.watch(_provider);
    ref.listenErrorBanner(
      _provider.select((s) => s.hasError ? ErrorBanner.fromError(s.error!) : null),
      onRetry: () => ref.refresh(_provider.future),
    );
    final c = context.gt;
    final data = poster.value;
    return Scaffold(
      backgroundColor: c.surfaceApp,
      appBar: GtAppBar(title: 'Poster mùa của tôi', showBack: true, onBack: _back),
      body: switch (data) {
        null => const Padding(padding: EdgeInsets.all(GtSpace.s5), child: GtSkeleton(height: 420)),
        PosterData(unlocked: true) => _body(data),
        _ => _Locked(data: data),
      },
    );
  }

  Widget _body(PosterData data) {
    final c = context.gt;
    final aspect = data.aspect;
    return ListView(
      padding: const EdgeInsets.fromLTRB(GtSpace.s5, GtSpace.s2, GtSpace.s5, GtSpace.s8),
      children: [
        // STT 3
        GtChoiceGroup<PosterAspect>(
          label: 'Khổ poster',
          choices: [for (final a in PosterAspect.values) GtChoice(value: a, label: a.label)],
          value: aspect,
          onChanged: (a) => unawaited(ref.read(_provider.notifier).setAspect(a)),
        ),
        const SizedBox(height: GtSpace.s4),
        // STT 2: bản xem trước, dựng lại ngay khi đổi khổ
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 280),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(GtRadius.lg),
                boxShadow: [
                  BoxShadow(
                    color: c.brandInk.withValues(alpha: 0.12),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(GtRadius.lg),
                child: AspectRatio(
                  aspectRatio: aspect.w / aspect.h,
                  child: FittedBox(
                    child: RepaintBoundary(
                      key: _posterKey,
                      child: PosterCanvas(
                        data: data,
                        aspect: aspect,
                        photos: _photos(data, aspect),
                        background: _background(data),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: GtSpace.s2),
        // MSG-25-05
        Text(
          msgBody(MsgCode.MSG_25_05),
          textAlign: TextAlign.center,
          style: GtTextStyles.bodySm.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: GtSpace.s3),
        // STT 4
        Center(
          child: GtButton.ghost(
            label: 'Đổi ảnh',
            icon: GtIconName.image,
            onPressed: data.photos.isEmpty ? null : () => unawaited(_pickPhotos(data)),
          ),
        ),
        const SizedBox(height: GtSpace.s3),
        // STT 5, A3: các mẫu admin đang bật; không hiện mẫu Premium bị khóa (BR-09)
        Text('Mẫu poster', style: GtTextStyles.labelMd.copyWith(color: c.textPrimary)),
        const SizedBox(height: GtSpace.s2),
        Wrap(
          spacing: GtSpace.s2,
          runSpacing: GtSpace.s2,
          children: [
            for (final t in data.templates)
              _TemplateChip(
                name: t.name,
                selected: t.id == data.template?.id,
                onTap: () => unawaited(ref.read(_provider.notifier).setTemplate(t.id)),
              ),
          ],
        ),
        const SizedBox(height: GtSpace.s6),
        // STT 6
        Row(
          children: [
            Expanded(
              child: GtButton.secondary(
                label: 'Tải về',
                icon: GtIconName.image,
                isLoading: _busy,
                onPressed: () => unawaited(_download(data)),
              ),
            ),
            const SizedBox(width: GtSpace.s3),
            Expanded(
              child: GtButton(
                label: 'Chia sẻ',
                icon: GtIconName.share,
                isLoading: _busy,
                onPressed: () => unawaited(_share(data)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Ô chọn mẫu (AC-02): mẫu đang dùng nền đậm.
class _TemplateChip extends StatelessWidget {
  const _TemplateChip({required this.name, required this.selected, required this.onTap});

  final String name;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final radius = BorderRadius.circular(GtRadius.md);
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? c.surfaceInverse : c.surfaceCard,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: selected ? BorderSide.none : BorderSide(color: c.borderStrong),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: GtSpace.s4),
              child: Center(
                widthFactor: 1,
                child: Text(
                  name,
                  style: GtTextStyles.labelMd.copyWith(
                    color: selected ? c.textOnInverse : c.textPrimary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A5: chưa đủ tem thì poster mờ, có ổ khóa, "Còn x nhiệm vụ nữa" và thanh tiến độ.
class _Locked extends StatelessWidget {
  const _Locked({required this.data});

  final PosterData data;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final progress = data.minStamps == 0 ? 1.0 : (data.stampCount / data.minStamps).clamp(0.0, 1.0);
    return ListView(
      padding: const EdgeInsets.fromLTRB(GtSpace.s5, GtSpace.s4, GtSpace.s5, GtSpace.s8),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 280),
            child: AspectRatio(
              aspectRatio: 9 / 16,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(GtRadius.lg),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ImageFiltered(
                      imageFilter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                      child: FittedBox(
                        child: PosterCanvas(
                          data: data,
                          aspect: PosterAspect.portrait,
                          photos: const [],
                        ),
                      ),
                    ),
                    ColoredBox(color: c.surfacePage.withValues(alpha: 0.6)),
                    Center(child: GtIcon(GtIconName.lock, size: 56, color: c.textPrimary)),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: GtSpace.s5),
        // STT 1
        Text(
          'Còn ${data.missing} nhiệm vụ nữa',
          textAlign: TextAlign.center,
          style: GtTextStyles.displaySm.copyWith(color: c.textPrimary),
        ),
        const SizedBox(height: GtSpace.s3),
        Semantics(
          label: 'Đã có ${data.stampCount} trên ${data.minStamps} tem',
          child: ClipRRect(
            borderRadius: BorderRadius.circular(GtRadius.pill),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              color: c.action,
              backgroundColor: c.surfaceSunken,
            ),
          ),
        ),
        const SizedBox(height: GtSpace.s6),
        GtButton(label: 'Xem nhiệm vụ tuần này', onPressed: () => context.go(Routes.app07Home)),
      ],
    );
  }
}

class _PickResult {
  const _PickResult.done(this.ids) : auto = false;
  const _PickResult.auto() : ids = const [], auto = true;

  final List<int> ids;
  final bool auto;
}

/// A2: bảng "Chọn ảnh cho poster".
class _PickSheet extends ConsumerStatefulWidget {
  const _PickSheet({required this.photos, required this.need, required this.initial});

  final List<PosterPhoto> photos;
  final int need;
  final List<int> initial;

  @override
  ConsumerState<_PickSheet> createState() => _PickSheetState();
}

class _PickSheetState extends ConsumerState<_PickSheet> {
  late final List<int> _chosen = [...widget.initial];

  // AC-04
  void _toggle(int stampId) {
    if (_chosen.contains(stampId)) {
      setState(() => _chosen.remove(stampId));
    } else if (_chosen.length >= widget.need) {
      showGtToast(msgBody(MsgCode.MSG_25_04, {'số': '${widget.need}'}), tone: GtTone.warning);
    } else {
      setState(() => _chosen.add(stampId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final ready = _chosen.length == widget.need;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // STT 8
        Text(
          'Đã chọn ${_chosen.length}/${widget.need}',
          style: GtTextStyles.labelMd.copyWith(color: c.textPrimary),
        ),
        Text(
          'Chọn đúng ${widget.need} ảnh, thứ tự chọn là thứ tự trên poster.',
          style: GtTextStyles.bodySm.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: GtSpace.s3),
        // STT 9
        Flexible(
          child: GridView.builder(
            shrinkWrap: true,
            itemCount: widget.photos.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: GtSpace.s2,
              crossAxisSpacing: GtSpace.s2,
              childAspectRatio: 3 / 4,
            ),
            itemBuilder: (context, i) {
              final photo = widget.photos[i];
              final order = _chosen.indexOf(photo.stampId);
              return _PickCell(
                photo: photo,
                order: order < 0 ? null : order + 1,
                onTap: () => _toggle(photo.stampId),
              );
            },
          ),
        ),
        const SizedBox(height: GtSpace.s4),
        // STT 10
        Row(
          children: [
            Expanded(
              child: GtButton.secondary(
                label: 'Tự chọn lại',
                onPressed: () => Navigator.of(context).pop(const _PickResult.auto()),
              ),
            ),
            const SizedBox(width: GtSpace.s3),
            Expanded(
              child: GtButton(
                label: 'Xong',
                onPressed: ready
                    ? () => Navigator.of(context).pop(_PickResult.done(List.of(_chosen)))
                    : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: GtSpace.s2),
      ],
    );
  }
}

class _PickCell extends ConsumerWidget {
  const _PickCell({required this.photo, required this.order, required this.onTap});

  final PosterPhoto photo;
  final int? order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.gt;
    final bytes = ref.watch(app25PhotoProvider(photo.stampId, thumb: true)).value;
    final chosen = order != null;
    return Semantics(
      button: true,
      selected: chosen,
      label: 'Ảnh tuần ${photo.weekNo}${chosen ? ', vị trí $order' : ''}',
      child: GestureDetector(
        onTap: onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(GtRadius.md),
              child: bytes == null
                  ? ColoredBox(color: c.surfaceSunken)
                  : Image.memory(bytes, fit: BoxFit.cover, gaplessPlayback: true),
            ),
            if (chosen)
              DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(color: c.action, width: 3),
                  borderRadius: BorderRadius.circular(GtRadius.md),
                ),
              ),
            Positioned(
              top: GtSpace.s1,
              right: GtSpace.s1,
              child: Container(
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: chosen ? c.action : c.surfaceCard.withValues(alpha: 0.8),
                  border: chosen ? null : Border.all(color: c.borderStrong),
                ),
                child: chosen
                    ? Text('$order', style: GtTextStyles.caption.copyWith(color: c.textOnBrand))
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
