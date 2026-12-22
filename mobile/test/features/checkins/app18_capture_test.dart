import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/features/checkins/data/dual_photo_service.dart';
import 'package:gotogether/features/checkins/domain/capture_models.dart';
import 'package:image/image.dart' as img;

class _Faces implements FaceCounter {
  _Faces(this.counts);
  final Map<String, int> counts;

  @override
  Future<int> count(String imagePath) async => counts[imagePath] ?? 0;
}

Uint8List _jpg(int w, int h) {
  final image = img.Image(width: w, height: h);
  img.fill(image, color: img.ColorRgb8(30, 120, 200));
  return Uint8List.fromList(img.encodeJpg(image));
}

void main() {
  test('BR-03 (APP-18): đồng hồ tính theo mốc hết giờ, không âm, định dạng m:ss', () {
    final deadline = DateTime.utc(2026, 12, 15, 10, 2);
    final start = DateTime.utc(2026, 12, 15, 10);
    expect(captureClockLabel(captureRemaining(deadline, start)), '2:00');
    expect(
      captureClockLabel(captureRemaining(deadline, start.add(const Duration(seconds: 78)))),
      '0:42',
    );
    expect(captureRemaining(deadline, deadline.add(const Duration(seconds: 5))), Duration.zero);
    expect(const Duration(seconds: 29) <= captureWarnBefore, isTrue);
    expect(const Duration(seconds: 31) <= captureWarnBefore, isFalse);
  });

  test('BR-05, BR-06 (APP-18): ảnh ghép nén còn tối đa 1080 px bề ngang, ảnh nhỏ ở góc', () {
    final bytes = composeDualImage(_jpg(2000, 3000), _jpg(1000, 1500));
    final out = img.decodeJpg(bytes)!;
    expect(out.width, DualPhotoService.maxWidth);
    expect(out.height, 1620);
    // Góc trên trái có khung trắng của ảnh camera trước, giữa ảnh vẫn là ảnh camera sau
    expect(out.getPixel(out.width ~/ 2, out.height - 10).b, greaterThan(150));
  });

  test('BR-07, V-03 (APP-18): đếm chung khuôn mặt của cả ảnh sau và ảnh trước', () async {
    final dir = Directory.systemTemp.createTempSync('app18');
    addTearDown(() => dir.deleteSync(recursive: true));
    final back = File('${dir.path}/back.jpg')..writeAsBytesSync(_jpg(400, 600));
    final front = File('${dir.path}/front.jpg')..writeAsBytesSync(_jpg(400, 600));

    var photo = await DualPhotoService(_Faces({back.path: 1, front.path: 1}))
        .process(backPath: back.path, frontPath: front.path);
    expect(photo.faceCount, 2);
    expect(File(photo.path).existsSync(), isTrue);

    photo = await DualPhotoService(_Faces({back.path: 1}))
        .process(backPath: back.path, frontPath: front.path);
    expect(photo.faceCount, lessThan(2));
  });
}
