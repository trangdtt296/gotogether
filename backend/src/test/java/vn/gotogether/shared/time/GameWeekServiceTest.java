package vn.gotogether.shared.time;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.Clock;
import java.time.Instant;
import java.time.ZoneId;
import java.time.ZonedDateTime;
import org.junit.jupiter.api.Test;

/** QĐ-50: tuần chơi từ 00:00:00 Thứ Hai đến 23:59:59 Chủ nhật theo giờ máy chủ. */
class GameWeekServiceTest {

  private final ZoneId zone = ZoneId.of("Asia/Ho_Chi_Minh");

  private GameWeekService serviceAt(String isoLocal) {
    Instant now = ZonedDateTime.parse(isoLocal + "+07:00[Asia/Ho_Chi_Minh]").toInstant();
    return new GameWeekService(Clock.fixed(now, zone));
  }

  @Test
  void QD50_giuaTuan_traVeThuHaiDenChuNhat() {
    var week = serviceAt("2026-12-03T15:30:00").currentWeek(); // Thứ Năm
    assertThat(week.start()).isEqualTo(ZonedDateTime.of(2026, 11, 30, 0, 0, 0, 0, zone));
    assertThat(week.end()).isEqualTo(ZonedDateTime.of(2026, 12, 6, 23, 59, 59, 0, zone));
  }

  @Test
  void QD50_dungNuaDemChuNhat_vanThuocTuanCu() {
    var service = serviceAt("2026-12-06T23:59:59");
    assertThat(service.currentWeek().start().getDayOfMonth()).isEqualTo(30);
  }

  @Test
  void QD50_khongGioThuHai_sangTuanMoi() {
    var week = serviceAt("2026-12-07T00:00:00").currentWeek();
    assertThat(week.start()).isEqualTo(ZonedDateTime.of(2026, 12, 7, 0, 0, 0, 0, zone));
  }

  @Test
  void QD50_contains_baoGomCaHaiDau() {
    var week = serviceAt("2026-12-03T10:00:00").currentWeek();
    assertThat(week.contains(week.start().toInstant())).isTrue();
    assertThat(week.contains(week.end().toInstant())).isTrue();
    assertThat(week.contains(week.end().toInstant().plusSeconds(1))).isFalse();
  }
}
