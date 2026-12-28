/// APP-23 Chi tiết tem – docs/srs/APP-23.md
///
/// Chưa làm: tem hiếm của nhiệm vụ bí mật (A3, QĐ-65).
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
import 'package:gotogether/core/error/app_failure.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/permissions/app_permissions.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/checkins/domain/capture_models.dart';
import 'package:gotogether/features/checkins/presentation/widgets/share_card.dart';
import 'package:gotogether/features/checkins/presentation/widgets/stamp_badge.dart';
import 'package:gotogether/features/passport/data/photo_saver.dart';
import 'package:gotogether/features/passport/domain/passport_models.dart';
import 'package:gotogether/features/passport/presentation/controllers/app23_stamp_controller.dart';
import 'package:gotogether/features/system_status/presentation/controllers/system_overlay_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

/// Ảnh kép do APP-18 ghép là ảnh dọc 3:4.
const double _photoRatio = 3 / 4;

class App23StampScreen extends ConsumerStatefulWidget {
  const App23StampScreen({super.key, required this.missionId, this.source});

  final int missionId;

  /// Nguồn mở (stamp_view): passport, mission, done, failed.
  final String? source;

  @override
  ConsumerState<App23StampScreen> createState() => _App23StampScreenState();
}

class _App23StampScreenState extends ConsumerState<App23StampScreen> {
  late int _missionId = widget.missionId;
  final GlobalKey _shareKey = GlobalKey();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    ref.read(analyticsTrackerProvider).track('stamp_view', {'source': widget.source});
  }

  void _track(String event) =>
      ref.read(analyticsTrackerProvider).track(event, {'missionId': _missionId});

  void _back() => context.canPop() ? context.pop() : context.go(Routes.app22Passport);

  // AC-03
  void _show(int? missionId) {
    if (missionId != null) setState(() => _missionId = missionId);
  }

  // V-01, E1
  Future<void> _notMine() async {
    final msg = msgInfo(MsgCode.MSG_23_02);
    await showGtDialog(context, title: msg.title, body: msg.body, confirmLabel: msg.buttons);
    if (mounted) _back();
  }

  // AC-01, A1
  Future<void> _download(Uint8List photo) async {
    if (_busy) return;
    setState(() => _busy = true);
    final result = await ref.read(photoSaverProvider).save(photo, logoColor: context.gt.brandCream);
    if (!mounted) return;
    setState(() => _busy = false);
    switch (result) {
      case SaveResult.saved:
        _track('photo_download');
        showGtToast(msgBody(MsgCode.MSG_23_01));
      case SaveResult.denied:
        // V-02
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
        showGtToast(msgBody(MsgCode.MSG_47_08), tone: GtTone.warning);
    }
  }

  // AC-04, A2
  Future<void> _share() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final boundary = _shareKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: 3);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      if (bytes == null) return;
      final file = File(
        '${Directory.systemTemp.path}/gotogether_share_${DateTime.now().millisecondsSinceEpoch}.png',
      );
      await file.writeAsBytes(bytes.buffer.asUint8List());
      await SharePlus.instance.share(ShareParams(files: [XFile(file.path, mimeType: 'image/png')]));
      _track('stamp_share');
      unawaited(file.delete().catchError((Object _) => file));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = stampDetailProvider(_missionId);
    ref
      ..listen(provider, (_, next) {
        final error = next.error;
        if (!next.isLoading && error is AppFailure && error.msgCode == MsgCode.MSG_23_02) {
          unawaited(_notMine());
        }
      })
      ..listenErrorBanner(
        provider.select((s) {
          final error = s.error;
          if (error == null || (error is AppFailure && error.msgCode == MsgCode.MSG_23_02)) {
            return null;
          }
          return ErrorBanner.fromError(error);
        }),
        onRetry: () => ref.refresh(provider.future),
      );
    final stamp = ref.watch(provider).value;
    final photo = stamp == null || stamp.photoHidden
        ? null
        : ref.watch(stampPhotoProvider(_missionId)).value;
    final c = context.gt;

    return Scaffold(
      backgroundColor: c.surfaceApp,
      appBar: GtAppBar(
        title: 'Chi tiết tem',
        showBack: true,
        onBack: _back,
        actions: [
          if (photo != null)
            GtIconButton(icon: GtIconName.share, tooltip: 'Chia sẻ', onPressed: _share),
        ],
      ),
      // STT 7
      bottomNavigationBar: stamp == null
          ? null
          : GtBottomBar(
              child: _Actions(
                // Chưa có ảnh hoặc ảnh bị ẩn thì không tải được
                onDownload: photo == null || _busy ? null : () => _download(photo),
                isDownloading: _busy,
                // AC-02
                onOpenMission: () => context.push(Routes.app09Mission(stamp.missionId)),
              ),
            ),
      body: stamp == null
          ? ref.watch(provider).isLoading
                ? const _Skeleton()
                : const SizedBox.shrink()
          : Stack(
              clipBehavior: Clip.none,
              children: [
                // Ảnh chia sẻ dựng ngoài màn hình
                if (photo != null)
                  Positioned(
                    left: -4000,
                    top: 0,
                    child: RepaintBoundary(
                      key: _shareKey,
                      child: ShareCard(
                        photo: MemoryImage(photo),
                        title: stamp.missionTitle,
                        difficulty: stamp.difficulty,
                        city: stamp.cityName,
                        dateLabel: stampDateLabel(stamp.completedAt),
                      ),
                    ),
                  ),
                Positioned.fill(
                  child: ColoredBox(color: c.surfaceApp, child: _content(context, stamp, photo)),
                ),
              ],
            ),
    );
  }

  Widget _content(BuildContext context, StampDetail stamp, Uint8List? photo) {
    final c = context.gt;
    final difficulty = switch (stamp.difficulty) {
      PassportDifficulty.easy => GtDifficulty.easy,
      PassportDifficulty.medium => GtDifficulty.medium,
      PassportDifficulty.hard => GtDifficulty.hard,
    };
    return ListView(
      padding: const EdgeInsets.fromLTRB(GtSpace.s5, GtSpace.s2, GtSpace.s5, GtSpace.s5),
      children: [
        // STT 3, 4
        GestureDetector(
          onHorizontalDragEnd: (d) {
            final v = d.primaryVelocity ?? 0;
            if (v < 0) _show(stamp.nextMissionId);
            if (v > 0) _show(stamp.prevMissionId);
          },
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(GtRadius.xl),
                child: AspectRatio(
                  aspectRatio: _photoRatio,
                  child: stamp.photoHidden
                      ? ColoredBox(
                          color: c.surfaceSunken,
                          // E2
                          child: Center(
                            child: Text(
                              'Ảnh đã bị ẩn',
                              style: GtTextStyles.labelMd.copyWith(color: c.textMuted),
                            ),
                          ),
                        )
                      : photo == null
                      ? const GtSkeleton(height: double.infinity)
                      : Image.memory(photo, fit: BoxFit.cover, gaplessPlayback: true),
                ),
              ),
              Positioned(
                right: -GtSpace.s2,
                bottom: -GtSpace.s5,
                child: StampBadge(
                  difficulty: stamp.difficulty,
                  city: stamp.cityName,
                  dateLabel: stampDateLabel(stamp.completedAt),
                  size: 112,
                ),
              ),
            ],
          ),
        ),
        // MSG-23-04
        if (stamp.leftGroup) ...[
          const SizedBox(height: GtSpace.s2),
          Padding(
            // chừa chỗ cho con tem chồng ở góc phải
            padding: const EdgeInsets.only(right: 112),
            child: Text(
              fillMsgParams(msgBody(MsgCode.MSG_23_04), {'tên nhóm': stamp.groupName}),
              style: GtTextStyles.caption.copyWith(color: c.textSecondary),
            ),
          ),
        ],
        const SizedBox(height: GtSpace.s6),
        // STT 5
        Row(
          children: [
            GtDifficultyBadge(difficulty: difficulty, points: '+${stamp.points}'),
            const SizedBox(width: GtSpace.s2),
            Text(
              'Tuần ${stamp.weekNo}',
              style: GtTextStyles.caption.copyWith(color: c.textSecondary),
            ),
          ],
        ),
        const SizedBox(height: GtSpace.s2),
        Text(stamp.missionTitle, style: GtTextStyles.displaySm.copyWith(color: c.textPrimary)),
        const SizedBox(height: GtSpace.s2),
        // STT 6
        Text(
          [stampTimeLabel(stamp.completedAt), ?stamp.place].join(', '),
          style: GtTextStyles.bodySm.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: GtSpace.s1),
        Text(
          completionGroupLine(stamp.groupName), // BR-04
          style: GtTextStyles.bodySm.copyWith(color: c.textPrimary),
        ),
      ],
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Đang tải',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(GtSpace.s5, GtSpace.s2, GtSpace.s5, GtSpace.s5),
        children: const [
          AspectRatio(
            aspectRatio: _photoRatio,
            child: GtSkeleton(height: double.infinity, radius: GtRadius.xl),
          ),
          SizedBox(height: GtSpace.s6),
          Align(alignment: Alignment.centerLeft, child: GtSkeleton.text(width: 120, height: 24)),
          SizedBox(height: GtSpace.s2),
          Align(alignment: Alignment.centerLeft, child: GtSkeleton.text(width: 240, height: 22)),
          SizedBox(height: GtSpace.s2),
          Align(alignment: Alignment.centerLeft, child: GtSkeleton.text(width: 200)),
        ],
      ),
    );
  }
}

/// STT 7: hai nút cạnh nhau; chữ hệ thống lớn thì xếp dọc, nút chính ở trên, để nhãn không bị cắt.
class _Actions extends StatelessWidget {
  const _Actions({
    required this.onDownload,
    required this.isDownloading,
    required this.onOpenMission,
  });

  final VoidCallback? onDownload;
  final bool isDownloading;
  final VoidCallback onOpenMission;

  @override
  Widget build(BuildContext context) {
    final stacked = MediaQuery.textScalerOf(context).scale(10) > 12;
    final download = GtButton.secondary(
      label: 'Tải ảnh',
      compact: !stacked,
      isLoading: isDownloading,
      onPressed: onDownload,
    );
    final mission = GtButton(label: 'Xem nhiệm vụ', compact: !stacked, onPressed: onOpenMission);
    if (stacked) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          mission,
          const SizedBox(height: GtSpace.s2),
          download,
        ],
      );
    }
    return Row(
      children: [
        Expanded(child: download),
        const SizedBox(width: GtSpace.s3),
        Expanded(child: mission),
      ],
    );
  }
}
