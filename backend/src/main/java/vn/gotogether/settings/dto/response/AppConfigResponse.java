package vn.gotogether.settings.dto.response;

import java.time.Instant;

/**
 * Cấu hình app đọc ở chế độ nền (APP-01 BR-11, APP-47). Dưới 2 KB (NFR của APP-47).
 *
 * @param maintenance chế độ bảo trì (MSG-47-02)
 * @param version phiên bản của đúng nền tảng đang hỏi (APP-47 BR-07)
 * @param splash thời gian của màn hình chờ APP-01
 * @param configSchedule lịch gọi lại cấu hình (APP-47 BR-08)
 */
public record AppConfigResponse(
    Maintenance maintenance, Version version, Splash splash, ConfigSchedule configSchedule) {

  /** {@code endAt} trống khi admin chưa đặt giờ kết thúc (APP-47 BR-03). */
  public record Maintenance(boolean enabled, Instant endAt) {}

  /** {@code storeUrl} trống khi chưa có đường dẫn cửa hàng. */
  public record Version(String minVersion, String latestVersion, String storeUrl) {}

  public record Splash(int minDisplayMs, int maxWaitMs) {}

  public record ConfigSchedule(int refreshMinutes, int resumeMinutes) {}
}
