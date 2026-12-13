package vn.gotogether.groups.service;

import vn.gotogether.shared.storage.FileStorage;

/** Địa chỉ xem ảnh của thành viên và nhóm. */
final class AvatarUrls {

  private AvatarUrls() {}

  /** Ảnh từ Google / Apple đã là địa chỉ đầy đủ; ảnh tự tải lên lưu khóa file. */
  static String view(FileStorage storage, String avatar) {
    if (avatar == null || avatar.isBlank()) {
      return null;
    }
    if (avatar.startsWith("https://") || avatar.startsWith("http://")) {
      return avatar;
    }
    return storage.publicUrl(avatar).orElse(null);
  }
}
