import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:gotogether/features/profile/domain/profile_rules.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'avatar_picker.g.dart';

/// Nguồn ảnh đại diện (AC-02; thuộc tính `source` của sự kiện `profile_photo`).
enum AvatarSource {
  camera('camera'),
  gallery('library');

  AvatarSource(this.analyticsValue);

  final String analyticsValue;
}

/// Kết quả chọn ảnh.
sealed class AvatarPickResult {
  const AvatarPickResult();
}

/// Người dùng hủy ở camera / thư viện.
class AvatarPickCancelled extends AvatarPickResult {
  const AvatarPickCancelled();
}

/// Đã từ chối quyền camera / thư viện trước đó (E4, MSG-05-09).
class AvatarPermissionDenied extends AvatarPickResult {
  const AvatarPermissionDenied();
}

/// Sai định dạng hoặc quá dung lượng (E3, V-08, MSG-05-08).
class AvatarInvalid extends AvatarPickResult {
  const AvatarInvalid();
}

/// Ảnh đã cắt vuông ở giữa và nén, sẵn sàng tải lên (BR-05).
class AvatarPicked extends AvatarPickResult {
  const AvatarPicked(this.jpegBytes);

  final Uint8List jpegBytes;
}

/// Chụp / chọn ảnh rồi tự cắt vuông ở giữa và nén (BR-05, A1 bước 2): không có màn hình cắt ảnh.
class AvatarPicker {
  AvatarPicker([ImagePicker? picker]) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  /// Cạnh ảnh sau khi cắt (px). Đủ nét cho ảnh đại diện lớn nhất trong app, file nhỏ để tải nhanh.
  static const outputSize = 720;

  /// Chất lượng JPEG khi nén.
  static const jpegQuality = 85;

  Future<AvatarPickResult> pick(AvatarSource source) async {
    final XFile? file;
    try {
      // Hệ thống tự xin quyền lần đầu (A1 bước 2). Giới hạn cạnh để HEIC trên iOS được đổi sang
      // JPEG và ảnh lớn được thu nhỏ trước khi đọc vào bộ nhớ.
      file = await _picker.pickImage(
        source: source == AvatarSource.camera ? ImageSource.camera : ImageSource.gallery,
        maxWidth: 2048,
        maxHeight: 2048,
        preferredCameraDevice: CameraDevice.front,
      );
    } on PlatformException catch (e) {
      if (e.code.contains('access_denied')) return const AvatarPermissionDenied();
      rethrow;
    }
    if (file == null) return const AvatarPickCancelled();

    // V-08: định dạng, dung lượng của ảnh gốc
    final ext = file.name.split('.').last.toLowerCase();
    final mime = file.mimeType?.toLowerCase();
    final typeOk =
        avatarExtensions.contains(ext) ||
        (mime != null && RegExp('image/(jpeg|png|heic|heif)').hasMatch(mime));
    if (!typeOk || await file.length() > avatarMaxBytes) return const AvatarInvalid();

    final bytes = await file.readAsBytes();
    final cropped = await compute(cropSquareJpeg, bytes);
    return cropped == null ? const AvatarInvalid() : AvatarPicked(cropped);
  }
}

/// Cắt hình vuông ở giữa, thu về [AvatarPicker.outputSize] px và nén JPEG (BR-05). Trả `null` nếu
/// không đọc được ảnh.
Uint8List? cropSquareJpeg(Uint8List bytes) {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) return null;
  final oriented = img.bakeOrientation(decoded);
  final side = oriented.width < oriented.height ? oriented.width : oriented.height;
  final square = img.copyCrop(
    oriented,
    x: (oriented.width - side) ~/ 2,
    y: (oriented.height - side) ~/ 2,
    width: side,
    height: side,
  );
  final out = side > AvatarPicker.outputSize
      ? img.copyResize(square, width: AvatarPicker.outputSize, height: AvatarPicker.outputSize)
      : square;
  return img.encodeJpg(out, quality: AvatarPicker.jpegQuality);
}

@riverpod
AvatarPicker avatarPicker(Ref ref) => AvatarPicker();
