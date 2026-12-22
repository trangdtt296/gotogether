/// APP-24 Album ảnh nhóm – docs/srs/APP-24.md
///
/// Khác wireframe: ảnh kép đã ghép sẵn camera trước ở góc (APP-18) nên ô ảnh không chồng thêm ảnh
/// camera trước; con tem nhỏ ở góc dùng hình theo độ khó.
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/error/app_failure.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/permissions/app_permissions.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/passport/domain/album_models.dart';
import 'package:gotogether/features/passport/domain/passport_models.dart';
import 'package:gotogether/features/passport/presentation/controllers/app24_album_controller.dart';
import 'package:gotogether/features/passport/presentation/screens/album_photo_viewer.dart';
import 'package:gotogether/features/system_status/presentation/controllers/system_overlay_controller.dart';
import 'package:material_ui/material_ui.dart';

/// Ô ảnh theo tỉ lệ wireframe 105 x 136.
const double _tileRatio = 105 / 136;

class App24AlbumScreen extends ConsumerStatefulWidget {
  const App24AlbumScreen({super.key, required this.groupId});

  final int groupId;

  @override
  ConsumerState<App24AlbumScreen> createState() => _App24AlbumScreenState();
}

class _App24AlbumScreenState extends ConsumerState<App24AlbumScreen> {
  int get _groupId => widget.groupId;

  bool _gone(Object? error) => error is AppFailure && error.msgCode == MsgCode.MSG_15_01;

  void _back() => context.canPop() ? context.pop() : context.go(Routes.app15Group(_groupId));

  // V-01, E2: không còn là thành viên → báo rồi về APP-11
  Future<void> _leave() async {
    final msg = msgInfo(MsgCode.MSG_15_01);
    await showGtDialog(
      context,
      title: msg.title,
      body: msg.body,
      icon: GtIconName.group,
      tone: GtTone.warning,
      confirmLabel: msg.buttons,
    );
    if (mounted) context.go(Routes.app11Groups);
  }

  // V-01
  Future<void> _denied() async {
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
  }

  void _onDownload(AlbumDownloadState? previous, AlbumDownloadState next) {
    if (next.groupId != _groupId || previous?.status == next.status) return;
    final notifier = ref.read(albumDownloadProvider.notifier);
    switch (next.status) {
      case AlbumDownloadStatus.done:
        // MSG-24-02
        showGtToast(msgBody(MsgCode.MSG_24_02, {'y': next.total}));
        notifier.reset();
      case AlbumDownloadStatus.denied:
        notifier.reset();
        unawaited(_denied());
      case AlbumDownloadStatus.failed:
        showGtToast(msgBody(MsgCode.MSG_47_08), tone: GtTone.warning);
        notifier.reset();
      case AlbumDownloadStatus.idle:
      case AlbumDownloadStatus.running:
      case AlbumDownloadStatus.interrupted:
        break;
    }
  }

  // AC-03, A2
  void _downloadAll(AlbumData data) {
    final ids = [
      for (final w in data.weeks)
        for (final p in w.photos) p.completionId,
    ];
    unawaited(
      ref
          .read(albumDownloadProvider.notifier)
          .start(_groupId, ids, logoColor: context.gt.brandCream),
    );
  }

  // AC-01: có tem thì mở APP-23. AC-04, A4 (QĐ-80): không có tem thì xem ảnh ngay tại đây.
  void _open(AlbumPhoto photo) {
    if (photo.hasStamp) {
      unawaited(context.push(Routes.app23Stamp(photo.missionId), extra: 'album'));
    } else {
      unawaited(showAlbumPhotoViewer(context, groupId: _groupId, completionId: photo.completionId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = app24AlbumProvider(_groupId);
    ref
      ..listen(provider, (_, next) {
        if (!next.isLoading && _gone(next.error)) unawaited(_leave());
      })
      ..listenErrorBanner(
        provider.select(
          (s) => s.hasError && !_gone(s.error) ? ErrorBanner.fromError(s.error!) : null,
        ),
        onRetry: () => ref.refresh(provider.future),
      )
      ..listen(albumDownloadProvider, _onDownload)
      // E1: mất mạng giữa chừng, "Thử lại" tải tiếp phần còn lại
      ..listenErrorBanner(
        albumDownloadProvider.select(
          (s) => s.groupId == _groupId && s.status == AlbumDownloadStatus.interrupted
              ? ErrorBanner.network
              : null,
        ),
        onRetry: () => ref.read(albumDownloadProvider.notifier).resume(),
      );

    final state = ref.watch(provider);
    final data = state.hasError ? null : state.value;
    final download = ref.watch(albumDownloadProvider);
    final mine = download.groupId == _groupId;
    final busy =
        mine &&
        (download.status == AlbumDownloadStatus.running ||
            download.status == AlbumDownloadStatus.interrupted);
    final c = context.gt;

    return Scaffold(
      backgroundColor: c.surfaceApp,
      appBar: GtAppBar(
        title: 'Album ảnh nhóm',
        showBack: true,
        onBack: _back,
        // STT 1
        actions: [
          if (data != null && data.seasons.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: GtSpace.s4),
              child: _SeasonPicker(
                seasons: data.seasons,
                selected: data.seasonId,
                onSelected: (id) => ref.read(albumSeasonProvider(_groupId).notifier).show(id),
              ),
            ),
        ],
      ),
      // STT 4
      bottomNavigationBar: data == null || data.photoCount == 0
          ? null
          : GtBottomBar(
              child: busy
                  ? _Progress(done: download.done, total: download.total)
                  : GtButton(label: 'Tải cả mùa', onPressed: () => _downloadAll(data)),
            ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(provider.future).then((_) {}, onError: (_) {}),
        color: c.action,
        child: data == null
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(GtSpace.s6),
                children: [if (state.isLoading) const _GridSkeleton()],
              )
            : data.weeks.isEmpty
            // A3
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  GtEmptyState(
                    title: 'Chưa có ảnh nào',
                    description: 'Hoàn thành nhiệm vụ để có ảnh kép đầu tiên.',
                  ),
                ],
              )
            : _Grid(groupId: _groupId, data: data, onOpen: _open),
      ),
    );
  }
}

/// STT 1: chọn mùa.
class _SeasonPicker extends StatelessWidget {
  const _SeasonPicker({required this.seasons, required this.selected, required this.onSelected});

  final List<AlbumOption> seasons;
  final int? selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final name = seasons.where((s) => s.id == selected).firstOrNull?.name ?? '';
    return PopupMenuButton<int>(
      tooltip: 'Chọn mùa',
      color: c.surfaceCard,
      position: PopupMenuPosition.under,
      onSelected: onSelected,
      itemBuilder: (_) => [
        for (final s in seasons) PopupMenuItem(value: s.id, child: Text(s.name)),
      ],
      child: Container(
        constraints: const BoxConstraints(minHeight: GtSize.touchMin),
        padding: const EdgeInsets.symmetric(horizontal: GtSpace.s3),
        decoration: BoxDecoration(
          color: c.surfaceCard,
          borderRadius: BorderRadius.circular(GtRadius.pill),
          border: Border.all(color: c.borderHairline, width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(name, style: GtTextStyles.labelMd.copyWith(color: c.textPrimary)),
            const SizedBox(width: GtSpace.s1),
            RotatedBox(
              quarterTurns: 1,
              child: GtIcon(GtIconName.chevronRight, size: GtSize.iconSm, color: c.textPrimary),
            ),
          ],
        ),
      ),
    );
  }
}

/// STT 2, 3: tiêu đề tuần và lưới ảnh 3 cột.
class _Grid extends StatelessWidget {
  const _Grid({required this.groupId, required this.data, required this.onOpen});

  final int groupId;
  final AlbumData data;
  final ValueChanged<AlbumPhoto> onOpen;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(GtSpace.s6, GtSpace.s2, GtSpace.s6, GtSpace.s2),
          sliver: SliverToBoxAdapter(
            child: Text(
              '${data.groupName}, ${data.photoCount} ảnh kép',
              style: GtTextStyles.labelMd.copyWith(color: c.textSecondary),
            ),
          ),
        ),
        for (final week in data.weeks) ...[
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(GtSpace.s6, GtSpace.s4, GtSpace.s6, GtSpace.s2),
            sliver: SliverToBoxAdapter(
              child: Semantics(
                header: true,
                child: Text(
                  'Tuần ${week.weekNo}',
                  style: GtTextStyles.labelLg.copyWith(color: c.textPrimary),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: GtSpace.s6),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
                childAspectRatio: _tileRatio,
              ),
              itemCount: week.photos.length,
              itemBuilder: (_, i) => _Tile(
                groupId: groupId,
                weekNo: week.weekNo,
                photo: week.photos[i],
                onTap: () => onOpen(week.photos[i]),
              ),
            ),
          ),
        ],
        const SliverToBoxAdapter(child: SizedBox(height: GtSpace.s6)),
      ],
    );
  }
}

class _Tile extends ConsumerWidget {
  const _Tile({
    required this.groupId,
    required this.weekNo,
    required this.photo,
    required this.onTap,
  });

  final int groupId;
  final int weekNo;
  final AlbumPhoto photo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.gt;
    final thumb = ref.watch(albumThumbProvider(groupId, photo.completionId));
    final bytes = thumb.value;
    final (color, text, icon) = switch (photo.difficulty) {
      PassportDifficulty.easy => (c.diffEasy, c.diffEasyText, GtIconName.pin),
      PassportDifficulty.medium => (c.diffMedium, c.diffMediumText, GtIconName.camera),
      PassportDifficulty.hard => (c.diffHard, c.diffHardText, GtIconName.star),
    };
    return Semantics(
      button: true,
      label: 'Ảnh kép tuần $weekNo',
      child: GestureDetector(
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(GtRadius.sm + 4),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (bytes != null)
                Image.memory(bytes, fit: BoxFit.cover, gaplessPlayback: true)
              else if (thumb.hasError)
                ColoredBox(
                  color: c.surfaceSunken,
                  child: Center(child: GtIcon(GtIconName.image, color: c.textMuted)),
                )
              else
                const GtSkeleton(height: double.infinity),
              // con tem nhỏ ở góc
              Positioned(
                right: GtSpace.s1,
                bottom: GtSpace.s1,
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: c.surfaceCard,
                    shape: BoxShape.circle,
                    border: Border.all(color: color, width: 2),
                  ),
                  child: Center(child: GtIcon(icon, size: 14, color: text)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A2: thanh tiến độ MSG-24-01.
class _Progress extends StatelessWidget {
  const _Progress({required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    return Semantics(
      liveRegion: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            msgBody(MsgCode.MSG_24_01, {'x': done, 'y': total}),
            textAlign: TextAlign.center,
            style: GtTextStyles.labelMd.copyWith(color: c.textPrimary),
          ),
          const SizedBox(height: GtSpace.s2),
          ClipRRect(
            borderRadius: BorderRadius.circular(GtRadius.pill),
            child: LinearProgressIndicator(
              value: total == 0 ? null : done / total,
              minHeight: 8,
              color: c.action,
              backgroundColor: c.surfaceSunken,
            ),
          ),
        ],
      ),
    );
  }
}

class _GridSkeleton extends StatelessWidget {
  const _GridSkeleton();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Đang tải',
      child: GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 3,
        mainAxisSpacing: 6,
        crossAxisSpacing: 6,
        childAspectRatio: _tileRatio,
        children: List.generate(
          9,
          (_) => const GtSkeleton(height: double.infinity, radius: GtRadius.md),
        ),
      ),
    );
  }
}
