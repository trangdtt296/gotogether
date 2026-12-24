package vn.gotogether.operations.service;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import java.util.function.Supplier;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Component;
import vn.gotogether.operations.dto.DashboardResponse;

/** ADM-02 BR-04: dùng lại kết quả đã tính trong tối đa 5 phút, theo từng bộ lọc. */
@Component
@RequiredArgsConstructor
public class DashboardCache {

  static final Duration TTL = Duration.ofMinutes(5);

  private final Clock clock;
  private final Map<Object, DashboardResponse> entries = new ConcurrentHashMap<>();

  DashboardResponse get(Object key, Supplier<DashboardResponse> compute) {
    Instant oldest = Instant.now(clock).minus(TTL);
    entries.values().removeIf(r -> !r.calculatedAt().isAfter(oldest));
    DashboardResponse cached = entries.get(key);
    if (cached != null) {
      return cached;
    }
    DashboardResponse fresh = compute.get();
    entries.put(key, fresh);
    return fresh;
  }

  public void clear() {
    entries.clear();
  }
}
