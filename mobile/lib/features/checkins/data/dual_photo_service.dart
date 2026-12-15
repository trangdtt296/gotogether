import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:gotogether/features/checkins/domain/capture_models.dart';
import 'package:image/image.dart' as img;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'dual_photo_service.g.dart';

/// Đếm khuôn mặt trong một ảnh (BR-07). Chỉ đếm, không nhận dạng danh tính, không lưu dữ liệu
/// sinh trắc học (NFR-06).
abstract interface class FaceCounter {
  Future<int> count(String imagePath);
}

class MlKitFaceCounter implements FaceCounter {
  const MlKitFaceCounter();

  @override
  Future<int> count(String imagePath) async {
    final detector = FaceDetector(options: FaceDetectorOptions(minFaceSize: 0.08));
    try {
      return (await detector.processImage(InputImage.fromFilePath(imagePath))).length;
    } finally {
      await detector.close();
    }
  }
}

/// Ghép ảnh camera sau với ảnh camera trước (nhỏ, ở góc) rồi đếm khuôn mặt (AC-01, BR-07).
class DualPhotoService {
  const DualPhotoService(this._faces);

  final FaceCounter _faces;

  /// BR-05: nén trước khi tải lên, mỗi ảnh khoảng 300–500 KB.
  static const maxWidth = 1080;
  static const jpegQuality = 80;

  Future<DualPhoto> process({required String backPath, required String frontPath}) async {
    final results = await Future.wait([
      _faces.count(backPath),
      _faces.count(frontPath),
      Isolate.run(
        () => composeDualImage(File(backPath).readAsBytesSync(), File(frontPath).readAsBytesSync()),
      ),
    ]);
    // BR-07: đếm chung cả khung hình sau và khung hình trước
    final faceCount = (results[0] as int) + (results[1] as int);
    final out = File(
      '${Directory.systemTemp.path}/dual_${DateTime.now().microsecondsSinceEpoch}.jpg',
    );
    await out.writeAsBytes(results[2] as Uint8List, flush: true);
    return DualPhoto(path: out.path, faceCount: faceCount, capturedAt: DateTime.now());
  }
}

/// Ảnh camera trước thu nhỏ còn 30% bề ngang, viền trắng, góc trên trái (không lưu vào thư viện).
Uint8List composeDualImage(Uint8List backBytes, Uint8List frontBytes) {
  var back = img.decodeImage(backBytes)!;
  var front = img.decodeImage(frontBytes)!;
  back = img.bakeOrientation(back);
  front = img.bakeOrientation(front);
  if (back.width > DualPhotoService.maxWidth) {
    back = img.copyResize(back, width: DualPhotoService.maxWidth);
  }
  final smallWidth = (back.width * 0.3).round();
  front = img.copyResize(front, width: smallWidth);
  const border = 6;
  final framed = img.Image(width: front.width + border * 2, height: front.height + border * 2);
  img.fill(framed, color: img.ColorRgb8(255, 255, 255));
  img.compositeImage(framed, front, dstX: border, dstY: border);
  final margin = (back.width * 0.04).round();
  img.compositeImage(back, framed, dstX: margin, dstY: margin);
  return Uint8List.fromList(img.encodeJpg(back, quality: DualPhotoService.jpegQuality));
}

@Riverpod(keepAlive: true)
FaceCounter faceCounter(Ref ref) => const MlKitFaceCounter();

@Riverpod(keepAlive: true)
DualPhotoService dualPhotoService(Ref ref) => DualPhotoService(ref.watch(faceCounterProvider));
