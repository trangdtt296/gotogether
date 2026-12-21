/// APP-24 A4 (QĐ-80): xem toàn màn hình ảnh không có tem của người xem, chỉ có Đóng và Tải ảnh.
library;

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/permissions/app_permissions.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/passport/data/photo_saver.dart';
import 'package:gotogether/features/passport/presentation/controllers/app24_album_controller.dart';
import 'package:material_ui/material_ui.dart';

/// Mở màn xem ảnh phủ lên APP-24.
Future<void> showAlbumPhotoViewer(
  BuildContext context, {
  required int groupId,
  required int completionId,
}) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => AlbumPhotoViewer(groupId: groupId, completionId: completionId),
    ),
  );
}

class AlbumPhotoViewer extends ConsumerStatefulWidget {
  const AlbumPhotoViewer({super.key, required this.groupId, required this.completionId});

  final int groupId;
  final int completionId;

  @override
  ConsumerState<AlbumPhotoViewer> createState() => _AlbumPhotoViewerState();
}

class _AlbumPhotoViewerState extends ConsumerState<AlbumPhotoViewer> {
  bool _busy = false;

  // AC-05, A4 bước 2, V-01
  Future<void> _download(Uint8List photo) async {
    if (_busy) return;
    setState(() => _busy = true);
    final result = await ref.read(photoSaverProvider).save(photo, logoColor: context.gt.brandCream);
    if (!mounted) return;
    setState(() => _busy = false);
    switch (result) {
      case SaveResult.saved:
        showGtToast(msgBody(MsgCode.MSG_23_01));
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
        showGtToast(msgBody(MsgCode.MSG_47_08), tone: GtTone.warning);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final photo = ref.watch(albumPhotoProvider(widget.groupId, widget.completionId));
    final bytes = photo.value;
    return Scaffold(
      backgroundColor: c.surfaceApp,
      appBar: GtAppBar(
        title: 'Ảnh kép',
        showBack: false,
        actions: [
          // APP-24 A4: nút "Đóng"
          GtIconButton(
            icon: GtIconName.close,
            tooltip: 'Đóng',
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ],
      ),
      bottomNavigationBar: GtBottomBar(
        child: GtButton(
          label: 'Tải ảnh',
          isLoading: _busy,
          onPressed: bytes == null || _busy ? null : () => unawaited(_download(bytes)),
        ),
      ),
      body: Center(
        child: bytes != null
            ? InteractiveViewer(child: Image.memory(bytes, fit: BoxFit.contain))
            : photo.hasError
            ? Text(
                msgBody(MsgCode.MSG_47_08),
                style: GtTextStyles.bodyMd.copyWith(color: c.textSecondary),
              )
            : const GtSkeleton(height: double.infinity),
      ),
    );
  }
}
