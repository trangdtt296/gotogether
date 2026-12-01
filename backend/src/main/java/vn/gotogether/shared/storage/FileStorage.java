package vn.gotogether.shared.storage;

import java.io.InputStream;

/** Lưu file (ảnh kép, ảnh nhóm, poster). Dev: thư mục local. Prod: kho S3 (làm ở KAN-16). */
public interface FileStorage {

  /** Lưu file, trả về khóa để đọc lại. */
  String save(String key, InputStream content);

  InputStream read(String key);

  void delete(String key);
}
