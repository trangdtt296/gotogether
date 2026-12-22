package vn.gotogether.shared.analytics;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

/**
 * Sự kiện đo lường phía máy chủ (KAN-20): các sự kiện ở mục "Sự kiện đo lường" của SRS xảy ra trên
 * máy chủ (thao tác Web admin, duyệt vào nhóm, trao huy hiệu…). Ghi một dòng log INFO qua logger
 * {@code analytics}: {@code event=<tên> khóa=giá trị …}; bản prod log JSON (ECS) nên lọc / đếm theo
 * {@code event=} được.
 *
 * <p>Sự kiện của app gửi Firebase Analytics ngay trên máy (không qua đây). Không ghi dữ liệu cá
 * nhân: email, tên, mật khẩu, OTP, token; chỉ ghi mã, số, trạng thái.
 */
public final class ServerEvents {

  private static final Logger LOG = LoggerFactory.getLogger("analytics");

  private ServerEvents() {}

  /**
   * @param event tên sự kiện đúng như SRS, vd {@code schedule_save}
   * @param keyValues cặp khóa, giá trị xen kẽ, vd {@code "changes", 3, "draft", true}
   */
  public static void record(String event, Object... keyValues) {
    if (keyValues.length % 2 != 0) {
      throw new IllegalArgumentException("Thuộc tính sự kiện phải là cặp khóa, giá trị");
    }
    if (!LOG.isInfoEnabled()) {
      return;
    }
    StringBuilder line = new StringBuilder("event=").append(event);
    for (int i = 0; i < keyValues.length; i += 2) {
      line.append(' ').append(keyValues[i]).append('=').append(keyValues[i + 1]);
    }
    LOG.info(line.toString());
  }
}
