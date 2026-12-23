package vn.gotogether.moderation.domain;

import java.util.Arrays;
import java.util.Optional;

/** Danh mục báo cáo (APP-43 BR-01). */
public enum ReportCategory {
  SAFETY("Sự cố an toàn tại địa điểm"),
  MISSION_INFO("Lỗi thông tin hoặc GPS của nhiệm vụ"),
  /** BR-09, QĐ-65: MVP chưa nhận vì chưa có thanh toán. */
  PAYMENT_TICKET("Vấn đề thanh toán hoặc vé"),
  APP_BUG("Lỗi kỹ thuật ứng dụng"),
  OTHER("Khác");

  private final String label;

  ReportCategory(String label) {
    this.label = label;
  }

  public String label() {
    return label;
  }

  /** Danh mục người dùng chọn được ở MVP. */
  public static Optional<ReportCategory> selectable(String name) {
    return Arrays.stream(values())
        .filter(c -> c != PAYMENT_TICKET && c.name().equals(name))
        .findFirst();
  }
}
