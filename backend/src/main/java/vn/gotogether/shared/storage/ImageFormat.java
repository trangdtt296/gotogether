package vn.gotogether.shared.storage;

import java.io.IOException;
import java.io.InputStream;
import java.io.UncheckedIOException;
import java.nio.charset.StandardCharsets;
import java.util.Optional;
import java.util.Set;
import org.springframework.web.multipart.MultipartFile;

/** Định dạng ảnh người dùng tải lên được (JPG, PNG, HEIC), nhận biết theo nội dung file. */
public enum ImageFormat {
  JPEG("jpg", "image/jpeg"),
  PNG("png", "image/png"),
  HEIC("heic", "image/heic");

  private static final Set<String> HEIC_BRANDS =
      Set.of("heic", "heix", "hevc", "hevx", "mif1", "msf1");

  private final String extension;
  private final String contentType;

  ImageFormat(String extension, String contentType) {
    this.extension = extension;
    this.contentType = contentType;
  }

  public String extension() {
    return extension;
  }

  public String contentType() {
    return contentType;
  }

  /** Đọc vài byte đầu, không tin tên file hay kiểu nội dung do app gửi. */
  public static Optional<ImageFormat> detect(MultipartFile file) {
    byte[] head;
    try (InputStream in = file.getInputStream()) {
      head = in.readNBytes(12);
    } catch (IOException e) {
      throw new UncheckedIOException(e);
    }
    if (head.length >= 3
        && (head[0] & 0xff) == 0xff
        && (head[1] & 0xff) == 0xd8
        && (head[2] & 0xff) == 0xff) {
      return Optional.of(JPEG);
    }
    if (head.length >= 8
        && (head[0] & 0xff) == 0x89
        && head[1] == 'P'
        && head[2] == 'N'
        && head[3] == 'G') {
      return Optional.of(PNG);
    }
    if (head.length >= 12
        && "ftyp".equals(new String(head, 4, 4, StandardCharsets.US_ASCII))
        && HEIC_BRANDS.contains(new String(head, 8, 4, StandardCharsets.US_ASCII))) {
      return Optional.of(HEIC);
    }
    return Optional.empty();
  }
}
