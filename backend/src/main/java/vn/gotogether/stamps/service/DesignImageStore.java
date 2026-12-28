package vn.gotogether.stamps.service;

import java.awt.image.BufferedImage;
import java.io.IOException;
import java.io.InputStream;
import java.io.UncheckedIOException;
import java.nio.ByteBuffer;
import java.time.Clock;
import java.time.YearMonth;
import java.time.format.DateTimeFormatter;
import java.util.Optional;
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

/** Ảnh admin tải lên ở ADM-20 (nền poster, hình tem): kiểm tra rồi lưu ở kho ảnh công khai. */
@Component
@RequiredArgsConstructor
class DesignImageStore {

  /** Khổ poster đúng bằng kích thước ảnh app xuất (APP-25 NFR). */
  enum Frame {
    PORTRAIT(1080, 1920, 5),
    SQUARE(1080, 1080, 5),
    STAMP_ICON(512, 512, 1);

    private final int width;
    private final int height;
    private final long maxBytes;

    Frame(int width, int height, int maxMegabytes) {
      this.width = width;
      this.height = height;
      this.maxBytes = maxMegabytes * 1024L * 1024;
    }
  }

  private static final int OPAQUE = 128;
  private static final int PNG_SIZE_OFFSET = 16;
  private static final DateTimeFormatter KEY_MONTH = DateTimeFormatter.ofPattern("yyyy/MM");

  private final FileStorage storage;
  private final Clock clock;

  /** V-01, V-03: PNG không quá dung lượng, đúng khung chuẩn, mở được. */
  static BufferedImage check(MultipartFile file, Frame frame) {
    if (file == null
        || file.isEmpty()
        || file.getSize() > frame.maxBytes
        || ImageFormat.detect(file).filter(t -> t == ImageFormat.PNG).isEmpty()
        || !hasSize(file, frame)) {
      throw new BusinessException(MsgCode.MSG_A20_01);
    }
    return read(file).orElseThrow(() -> new BusinessException(MsgCode.MSG_A20_01));
  }

  /** V-03, V-04: nền trong suốt, vì app tô lại hình bằng màu của con tem. */
  static void checkStampIcon(MultipartFile file) {
    BufferedImage image = check(file, Frame.STAMP_ICON);
    int right = image.getWidth() - 1;
    int bottom = image.getHeight() - 1;
    boolean clearCorners =
        alpha(image, 0, 0) == 0
            && alpha(image, right, 0) == 0
            && alpha(image, 0, bottom) == 0
            && alpha(image, right, bottom) == 0;
    if (!clearCorners || !hasDrawing(image)) {
      throw new BusinessException(MsgCode.MSG_A20_04);
    }
  }

  /** Ít nhất 1% điểm ảnh nhìn thấy được, để không nhận ảnh trống. */
  private static boolean hasDrawing(BufferedImage image) {
    int needed = image.getWidth() * image.getHeight() / 100;
    int seen = 0;
    for (int y = 0; y < image.getHeight(); y++) {
      for (int x = 0; x < image.getWidth(); x++) {
        if (alpha(image, x, y) >= OPAQUE && ++seen >= needed) {
          return true;
        }
      }
    }
    return false;
  }

  private static int alpha(BufferedImage image, int x, int y) {
    return image.getRGB(x, y) >>> 24;
  }

  /** Gọi trong giao dịch; giao dịch hủy thì tệp đã lưu cũng bị xóa. */
  String save(MultipartFile file, String folder) {
    String key =
        folder
            + "/"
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

  /** Gọi trong giao dịch; chỉ xóa tệp khi giao dịch đã lưu. */
  void deleteAfterCommit(String... keys) {
    TransactionSynchronizationManager.registerSynchronization(
        new TransactionSynchronization() {
          @Override
          public void afterCommit() {
            for (String key : keys) {
              storage.delete(key);
            }
          }
        });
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

  private static Optional<BufferedImage> read(MultipartFile file) {
    try (InputStream in = file.getInputStream()) {
      return Optional.ofNullable(ImageIO.read(in));
    } catch (IOException e) {
      return Optional.empty();
    }
  }
}
