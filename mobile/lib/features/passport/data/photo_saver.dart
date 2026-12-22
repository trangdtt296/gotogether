import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:gal/gal.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'photo_saver.g.dart';

enum SaveResult { saved, denied, failed }

/// APP-23 AC-01: lưu ảnh vào thư viện ảnh của máy.
class PhotoSaver {
  const PhotoSaver();

  Future<SaveResult> save(
    Uint8List photo, {
    required Color logoColor,

    /// Poster (APP-25) đã có logo riêng nên không thêm logo ở góc.
    bool withLogo = true,
  }) async {
    try {
      // V-02: chỉ xin quyền thêm ảnh
      if (!await Gal.hasPermission() && !await Gal.requestPermission()) return SaveResult.denied;
      await Gal.putImageBytes(
        withLogo ? await _withLogo(photo, logoColor) : photo,
        name: 'gotogether_${DateTime.now().millisecondsSinceEpoch}',
      );
      return SaveResult.saved;
    } on GalException catch (e) {
      return e.type == GalExceptionType.permissionDenied ? SaveResult.denied : SaveResult.failed;
    } on Exception {
      return SaveResult.failed;
    }
  }

  /// BR-03: ảnh tải về có logo nhỏ GoTogether ở góc; giữ nguyên cỡ ảnh gốc.
  Future<Uint8List> _withLogo(Uint8List photo, Color color) async {
    final codec = await ui.instantiateImageCodec(photo);
    final image = (await codec.getNextFrame()).image;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..drawImage(image, Offset.zero, Paint());
    final size = image.width * 0.045;
    final text = TextPainter(
      text: TextSpan(
        text: 'GoTogether',
        style: TextStyle(
          color: color,
          fontSize: size,
          fontWeight: FontWeight.w800,
          shadows: [Shadow(blurRadius: size / 4)],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    // Góc dưới trái: góc còn lại là chỗ ảnh camera trước
    text.paint(canvas, Offset(size, image.height - text.height - size));
    final picture = recorder.endRecording();
    final result = await picture.toImage(image.width, image.height);
    final data = await result.toByteData(format: ui.ImageByteFormat.png);
    text.dispose();
    picture.dispose();
    image.dispose();
    result.dispose();
    return data!.buffer.asUint8List();
  }
}

@riverpod
PhotoSaver photoSaver(Ref ref) => const PhotoSaver();
