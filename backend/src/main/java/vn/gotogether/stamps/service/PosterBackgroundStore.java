package vn.gotogether.stamps.service;

import java.io.IOException;
import java.io.InputStream;
import java.io.UncheckedIOException;
import java.nio.ByteBuffer;
import java.time.Clock;
import java.time.YearMonth;
import java.time.format.DateTimeFormatter;
import java.util.UUID;
import javax.imageio.ImageIO;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Component;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;
import org.springframework.web.multipart.MultipartFile;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.shared.storage.FileStorage;
import vn.gotogether.shared.storage.ImageFormat;

/** Ảnh nền của mẫu poster (ADM-20): kiểm tra khung chuẩn rồi lưu ở kho ảnh công khai. */
@Component
@RequiredArgsConstructor
class PosterBackgroundStore {

  /** Đúng bằng kích thước ảnh app xuất (APP-25 NFR). */
  enum Frame {
    PORTRAIT(1080, 1920),
    SQUARE(1080, 1080);

    private final int width;
    private final int height;

    Frame(int width, int height) {
      this.width = width;
      this.height = height;
    }
  }

  private static final long MAX_BYTES = 5L * 1024 * 1024;
  private static final int PNG_SIZE_OFFSET = 16;
  private static final DateTimeFormatter KEY_MONTH = DateTimeFormatter.ofPattern("yyyy/MM");

  private final FileStorage storage;
  private final Clock clock;

  /** V-01: PNG tối đa 5 MB, đúng khung chuẩn, mở được. */
  static void check(MultipartFile file, Frame frame) {
    if (file == null
        || file.isEmpty()
        || file.getSize() > MAX_BYTES
        || ImageFormat.detect(file).filter(t -> t == ImageFormat.PNG).isEmpty()
        || !hasSize(file, frame)
        || !readable(file)) {
      throw new BusinessException(MsgCode.MSG_A20_01);
    }
  }

  /** Gọi trong giao dịch; giao dịch hủy thì tệp đã lưu cũng bị xóa. */
  String save(MultipartFile file) {
    String key =
        "poster-templates/"
            + YearMonth.now(clock).format(KEY_MONTH)
            + "/"
            + UUID.randomUUID().toString().replace("-", "")
            + ".png";
    TransactionSynchronizationManager.registerSynchronization(
        new TransactionSynchronization() {
          @Override
          public void afterCompletion(int status) {
            if (status == STATUS_ROLLED_BACK) {
              storage.delete(key);
            }
          }
        });
    try (InputStream in = file.getInputStream()) {
      return storage.save(key, in, file.getSize(), ImageFormat.PNG.contentType());
    } catch (IOException e) {
      throw new UncheckedIOException(e);
    }
  }

  /** Đọc kích thước ở đầu tệp PNG trước, để không giải nén ảnh quá lớn. */
  private static boolean hasSize(MultipartFile file, Frame frame) {
    try (InputStream in = file.getInputStream()) {
      byte[] head = in.readNBytes(PNG_SIZE_OFFSET + 2 * Integer.BYTES);
      if (head.length < PNG_SIZE_OFFSET + 2 * Integer.BYTES) {
        return false;
      }
      ByteBuffer size = ByteBuffer.wrap(head, PNG_SIZE_OFFSET, 2 * Integer.BYTES);
      return size.getInt() == frame.width && size.getInt() == frame.height;
    } catch (IOException e) {
      throw new UncheckedIOException(e);
    }
  }

  private static boolean readable(MultipartFile file) {
    try (InputStream in = file.getInputStream()) {
      return ImageIO.read(in) != null;
    } catch (IOException e) {
      return false;
    }
  }
}
