package vn.gotogether.notifications.service;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.Clock;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;

class QuietHoursTest {

  /** Đồng hồ máy chủ chạy UTC, khung giờ tính theo giờ Việt Nam. */
  @ParameterizedTest
  @CsvSource({
    "21:59:59, false",
    "22:00:00, true",
    "23:00:00, true",
    "00:30:00, true",
    "06:59:59, true",
    "07:00:00, false",
    "12:00:00, false"
  })
  void V_02_ADM21_khongGuiTu22hToi7h_gioVietNam(String vnTime, boolean quiet) {
    Clock clock =
        Clock.fixed(
            OffsetDateTime.parse("2026-12-24T" + vnTime + "+07:00").toInstant(), ZoneOffset.UTC);
    assertThat(new QuietHours(clock).active()).isEqualTo(quiet);
  }
}
