package vn.gotogether.shared.config;

import java.nio.charset.StandardCharsets;
import java.util.Locale;
import org.springframework.context.MessageSource;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.support.ResourceBundleMessageSource;

/**
 * Nội dung MSG cho thuộc tính {@code detail} của ProblemDetail ({@code i18n/errors_vi.properties},
 * sinh từ msg-catalog).
 *
 * <p>Khai báo tường minh vì cấu hình tự động của Spring Boot chỉ bật khi có file gốc {@code
 * i18n/errors.properties}; repo chỉ có bản tiếng Việt nên trước đây {@code detail} trả về mã MSG
 * thay vì nội dung.
 *
 * <p>Locale khác {@code vi} (vd máy chạy {@code en_VN}, hoặc client gửi {@code Accept-Language:
 * en}) dùng bản tiếng Việt; thiếu dự phòng này thì Spring Security ném {@code
 * MissingResourceException}.
 */
@Configuration
public class MessageSourceConfig {

  @Bean
  MessageSource messageSource() {
    ResourceBundleMessageSource source = new ResourceBundleMessageSource();
    source.setBasename("i18n/errors");
    source.setDefaultEncoding(StandardCharsets.UTF_8.name());
    source.setDefaultLocale(Locale.forLanguageTag("vi"));
    return source;
  }
}
