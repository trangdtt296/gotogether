package vn.gotogether.shared.config;

import java.time.Clock;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

/**
 * Đồng hồ dùng chung theo giờ máy chủ. Code nghiệp vụ lấy thời gian qua bean {@link Clock}, không
 * gọi {@code now()} trực tiếp, để test được (QĐ-50).
 */
@Configuration
public class ClockConfig {

  @Bean
  Clock clock(AppProperties props) {
    return Clock.system(props.timeZone());
  }
}
