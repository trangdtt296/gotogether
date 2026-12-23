import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:gotogether/features/support/domain/support_models.dart';
import 'package:image_picker/image_picker.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'support_photo_picker.g.dart';

/// Ảnh vừa chọn; `hasInvalid` khi có ảnh bị bỏ vì sai định dạng hoặc quá nặng (E3).
typedef SupportPhotoPick = ({List<SupportPhoto> photos, bool hasInvalid});

/// Chọn ảnh đính kèm từ thư viện (A1, AC-03).
class SupportPhotoPicker {
  SupportPhotoPicker([ImagePicker? picker]) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  /// Mục 12: cạnh dài tối đa trước khi tải lên.
  static const double maxSide = 1600;
  static const quality = 85;

  Future<SupportPhotoPick> pick(int limit) async {
    final List<XFile> files;
    try {
      // Giới hạn cạnh để HEIC của iPhone được đổi sang JPEG. Không cần quyền thư viện vì không đọc
      // thông tin chụp của ảnh gốc
      files = await _picker.pickMultiImage(
        maxWidth: maxSide,
        maxHeight: maxSide,
        imageQuality: quality,
        limit: limit,
        requestFullMetadata: false,
      );
    } on PlatformException catch (e) {
      debugPrint('[support] Đọc ảnh lỗi: ${e.code}');
      return (photos: const <SupportPhoto>[], hasInvalid: true);
    }
    final photos = <SupportPhoto>[];
    var hasInvalid = false;
    // Android cũ không giới hạn được số ảnh trong thư viện
    for (final file in files.take(limit)) {
      final photo = await file.length() > supportPhotoMaxBytes
          ? null
          : readSupportPhoto(await file.readAsBytes());
      photo == null ? hasInvalid = true : photos.add(photo);
    }
    return (photos: photos, hasInvalid: hasInvalid);
  }
}

/// V-04: JPG hoặc PNG, nhận biết theo nội dung như máy chủ; khác thì trả `null`.
SupportPhoto? readSupportPhoto(Uint8List bytes) {
  bool startsWith(List<int> head) =>
      bytes.length >= head.length && listEquals(bytes.sublist(0, head.length), head);
  if (bytes.length > supportPhotoMaxBytes) return null;
  if (startsWith(const [0xff, 0xd8, 0xff])) return SupportPhoto(bytes: bytes, isPng: false);
  if (startsWith(const [0x89, 0x50, 0x4e, 0x47])) return SupportPhoto(bytes: bytes, isPng: true);
  return null;
}

@riverpod
SupportPhotoPicker supportPhotoPicker(Ref ref) => SupportPhotoPicker();
