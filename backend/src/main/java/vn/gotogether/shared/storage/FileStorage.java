package vn.gotogether.shared.storage;

import java.io.InputStream;
import java.util.Optional;

/**
 * Lưu file (ảnh kép, ảnh nhóm, poster…). Dev: thư mục local ({@link LocalFileStorage}). Prod: kho
 * S3-compatible ({@link S3FileStorage}, KAN-16).
 *
 * <p>Khóa file do module gọi tự đặt, dạng {@code <loại>/<năm>/<tháng>/<mã ngẫu nhiên>.<đuôi>}, chỉ
 * gồm chữ thường, số và {@code - _ . /}; không chứa thông tin cá nhân (NFR-06).
 */
public interface FileStorage {

  /**
   * Lưu file, trả về khóa để đọc lại.
   *
   * @param size số byte của nội dung
   * @param contentType kiểu nội dung, vd {@code image/jpeg}
   * @throws FileTooLargeException khi vượt {@code app.storage.max-object-size}
   */
  String save(String key, InputStream content, long size, String contentType);

  InputStream read(String key);

  /** Xóa file; không có file thì bỏ qua. Dùng cho các job xóa theo chính sách lưu trữ. */
  void delete(String key);

  /**
   * Địa chỉ công khai qua CDN ({@code app.storage.public-base-url}); rỗng khi chưa cấu hình CDN.
   * Chỉ dùng cho file công khai (poster, hình tem); ảnh riêng tư của nhóm không trả địa chỉ này.
   */
  Optional<String> publicUrl(String key);

  /**
   * Chỉ ảnh đại diện, ảnh nhóm và nền mẫu poster được xem công khai; ảnh check-in, album là riêng
   * tư (NFR-06).
   */
  static boolean isPublic(String key) {
    return key.startsWith("avatars/")
        || key.startsWith("group-avatars/")
        || key.startsWith("poster-templates/");
  }
}
