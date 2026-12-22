package vn.gotogether.shared.mail;

import java.time.Duration;
import java.util.List;
import java.util.Map;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.http.MediaType;
import org.springframework.http.client.SimpleClientHttpRequestFactory;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestClient;
import vn.gotogether.shared.config.AppProperties;

/**
 * Gửi email qua API HTTPS của Brevo (cổng 443). Dùng khi máy chủ chặn cổng SMTP, vd Render Free.
 * Khóa {@code BREVO_API_KEY} chỉ đặt bằng biến môi trường; không ghi nội dung email (có mã OTP) vào
 * log.
 */
@Component
@ConditionalOnProperty(name = "app.mail.mode", havingValue = "brevo")
public class BrevoMailSender implements AppMailSender {

  private static final String DEFAULT_BASE = "https://api.brevo.com";

  private final RestClient http;
  private final String from;

  @Autowired
  public BrevoMailSender(AppProperties props) {
    this(props, RestClient.builder().requestFactory(timeouts()));
  }

  BrevoMailSender(AppProperties props, RestClient.Builder builder) {
    AppProperties.Brevo brevo = props.mail().brevo();
    if (brevo == null || brevo.apiKey() == null || brevo.apiKey().isBlank()) {
      throw new IllegalStateException("Thiếu BREVO_API_KEY khi app.mail.mode=brevo");
    }
    String base =
        brevo.baseUrl() == null || brevo.baseUrl().isBlank() ? DEFAULT_BASE : brevo.baseUrl();
    this.http = builder.baseUrl(base).defaultHeader("api-key", brevo.apiKey()).build();
    this.from = props.mail().from();
  }

  /** Giống SMTP: không chờ vô hạn để không giữ request (và kết nối DB) khi Brevo treo. */
  private static SimpleClientHttpRequestFactory timeouts() {
    SimpleClientHttpRequestFactory factory = new SimpleClientHttpRequestFactory();
    factory.setConnectTimeout(Duration.ofSeconds(5));
    factory.setReadTimeout(Duration.ofSeconds(10));
    return factory;
  }

  @Override
  public void send(String to, String subject, String body) {
    http.post()
        .uri("/v3/smtp/email")
        .contentType(MediaType.APPLICATION_JSON)
        .body(
            Map.of(
                "sender",
                Map.of("email", from, "name", "GoTogether"),
                "to",
                List.of(Map.of("email", to)),
                "subject",
                subject,
                "textContent",
                body))
        .retrieve()
        .toBodilessEntity();
  }
}
