package vn.gotogether.shared.web;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.time.Clock;
import java.time.Instant;
import java.time.ZoneId;
import java.util.List;
import org.junit.jupiter.api.Test;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.util.unit.DataSize;
import vn.gotogether.shared.config.AppProperties;

class HealthControllerTest {

  private final ZoneId zone = ZoneId.of("Asia/Ho_Chi_Minh");
  private final AppProperties props =
      new AppProperties(
          "dev",
          "0.1.0",
          zone,
          null,
          new AppProperties.Storage("local", "./storage-dev", "", DataSize.ofMegabytes(10), null),
          new AppProperties.Mail("log", "no-reply@gotogether.vn", null),
          new AppProperties.Push("log", "", ""),
          new AppProperties.Cors(List.of("http://localhost:3000")),
          null,
          null);
  private final Clock clock = Clock.fixed(Instant.parse("2026-12-01T01:00:00Z"), zone);
  private final MockMvc mvc =
      MockMvcBuilders.standaloneSetup(new HealthController(props, clock)).build();

  @Test
  void healthTraVeTrangThaiVaMoiTruong() throws Exception {
    mvc.perform(get("/public/health"))
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.status").value("UP"))
        .andExpect(jsonPath("$.env").value("dev"))
        .andExpect(jsonPath("$.gameTimeZone").value("Asia/Ho_Chi_Minh"));
  }
}
