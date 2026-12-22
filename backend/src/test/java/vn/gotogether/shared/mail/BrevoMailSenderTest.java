package vn.gotogether.shared.mail;

import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.springframework.test.web.client.match.MockRestRequestMatchers.header;
import static org.springframework.test.web.client.match.MockRestRequestMatchers.jsonPath;
import static org.springframework.test.web.client.match.MockRestRequestMatchers.method;
import static org.springframework.test.web.client.match.MockRestRequestMatchers.requestTo;
import static org.springframework.test.web.client.response.MockRestResponseCreators.withServerError;
import static org.springframework.test.web.client.response.MockRestResponseCreators.withStatus;

import org.junit.jupiter.api.Test;
import org.springframework.http.HttpMethod;
import org.springframework.http.HttpStatus;
import org.springframework.test.web.client.MockRestServiceServer;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientException;
import vn.gotogether.shared.config.AppProperties;

/** Gửi email qua API Brevo khi máy chủ chặn cổng SMTP (Render Free). */
class BrevoMailSenderTest {

  private static AppProperties props(String apiKey) {
    return new AppProperties(
        null,
        null,
        null,
        null,
        null,
        new AppProperties.Mail(
            "brevo",
            "no-reply@gotogether.vn",
            new AppProperties.Brevo(apiKey, "https://brevo.test")),
        null,
        null,
        null,
        null);
  }

  @Test
  void guiDungApiBrevoVoiKhoaVaNguoiGui() {
    RestClient.Builder builder = RestClient.builder();
    MockRestServiceServer server = MockRestServiceServer.bindTo(builder).build();
    server
        .expect(requestTo("https://brevo.test/v3/smtp/email"))
        .andExpect(method(HttpMethod.POST))
        .andExpect(header("api-key", "k-test"))
        .andExpect(jsonPath("$.sender.email").value("no-reply@gotogether.vn"))
        .andExpect(jsonPath("$.to[0].email").value("a@example.com"))
        .andExpect(jsonPath("$.subject").value("Mã xác thực"))
        .andExpect(jsonPath("$.textContent").value("123456"))
        .andRespond(withStatus(HttpStatus.CREATED));

    new BrevoMailSender(props("k-test"), builder).send("a@example.com", "Mã xác thực", "123456");

    server.verify();
  }

  @Test
  void brevoLoiThiBaoLoiDeLuongGuiOtpXuLy() {
    RestClient.Builder builder = RestClient.builder();
    MockRestServiceServer server = MockRestServiceServer.bindTo(builder).build();
    server.expect(requestTo("https://brevo.test/v3/smtp/email")).andRespond(withServerError());

    BrevoMailSender sender = new BrevoMailSender(props("k-test"), builder);

    assertThatThrownBy(() -> sender.send("a@example.com", "x", "y"))
        .isInstanceOf(RestClientException.class);
  }

  @Test
  void thieuKhoaThiKhongKhoiDong() {
    assertThatThrownBy(() -> new BrevoMailSender(props(""), RestClient.builder()))
        .isInstanceOf(IllegalStateException.class)
        .hasMessageContaining("BREVO_API_KEY");
  }
}
