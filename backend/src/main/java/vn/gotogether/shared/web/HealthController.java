package vn.gotogether.shared.web;

import java.time.Clock;
import java.time.OffsetDateTime;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.shared.config.AppProperties;
import vn.gotogether.shared.security.PublicAccess;

/** Kiểm tra backend đang chạy. App (APP-01) và Web (ADM-01) gọi để hiện trạng thái kết nối. */
@RestController
@RequestMapping(ApiPaths.PUBLIC)
public class HealthController {

  private final AppProperties props;
  private final Clock clock;

  public HealthController(AppProperties props, Clock clock) {
    this.props = props;
    this.clock = clock;
  }

  /** Kết quả health. */
  public record HealthResponse(
      String status, String env, String version, OffsetDateTime serverTime, String gameTimeZone) {}

  @PublicAccess
  @GetMapping("/health")
  public HealthResponse health() {
    return new HealthResponse(
        "UP",
        props.env(),
        props.version(),
        OffsetDateTime.now(clock),
        props.timeZone().getId());
  }
}
