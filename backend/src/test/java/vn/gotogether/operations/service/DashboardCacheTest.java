package vn.gotogether.operations.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

import java.time.Clock;
import java.time.Instant;
import java.util.List;
import org.junit.jupiter.api.Test;
import vn.gotogether.operations.dto.DashboardResponse;

class DashboardCacheTest {

  @Test
  void AT_02_ADM02_sau5PhutThiTinhLai() {
    Instant start = Instant.parse("2026-12-24T02:00:00Z");
    Clock clock = mock(Clock.class);
    DashboardCache cache = new DashboardCache(clock);

    when(clock.instant()).thenReturn(start);
    DashboardResponse first = cache.get("k", () -> at(start));
    assertThat(cache.get("khac", () -> at(start))).isNotSameAs(first);

    when(clock.instant()).thenReturn(start.plusSeconds(299));
    assertThat(cache.get("k", () -> at(start.plusSeconds(299)))).isSameAs(first);

    when(clock.instant()).thenReturn(start.plusSeconds(300));
    assertThat(cache.get("k", () -> at(start.plusSeconds(300)))).isNotSameAs(first);
  }

  private static DashboardResponse at(Instant calculatedAt) {
    return new DashboardResponse(
        null,
        List.of(),
        null,
        List.of(),
        "2026-12",
        List.of(),
        40,
        List.of(),
        List.of(),
        null,
        0,
        null,
        0,
        0,
        0,
        null,
        List.of(),
        calculatedAt);
  }
}
