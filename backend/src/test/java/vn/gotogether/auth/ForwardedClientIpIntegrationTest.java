package vn.gotogether.auth;

import static org.assertj.core.api.Assertions.assertThat;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.util.concurrent.ThreadLocalRandom;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.SpringBootTest.WebEnvironment;
import org.springframework.jdbc.core.JdbcTemplate;
import vn.gotogether.shared.web.ClientIpFilter;
import vn.gotogether.support.CommittedTestData;

/**
 * Chạy sau reverse proxy: IP dùng cho giới hạn theo IP (APP-03 BR-13) là IP client trong {@code
 * X-Forwarded-For}, không phải IP của proxy ({@code server.forward-headers-strategy=native}). Chạy
 * Tomcat thật vì MockMvc không đi qua RemoteIpValve; request từ 127.0.0.1 nên được coi là proxy tin
 * cậy.
 *
 * <p>Chỉ mở cổng trên 127.0.0.1: nếu mở trên mọi địa chỉ, macOS cho trùng cổng với chương trình
 * khác đang nghe 127.0.0.1 và request đi nhầm sang chương trình đó.
 */
@SpringBootTest(
    webEnvironment = WebEnvironment.RANDOM_PORT,
    properties = {
      "server.address=127.0.0.1",
      "app.client-ip.web-proxy-secret=" + ForwardedClientIpIntegrationTest.SECRET
    })
class ForwardedClientIpIntegrationTest {

  static final String SECRET = "khoa-chung-chi-dung-trong-test";

  /** Địa chỉ thật của Cloudflare và Vercel gặp trong nhật ký bản dev. */
  private static final String CLOUDFLARE = "172.69.166.101";

  private static final String VERCEL = "52.70.10.20";

  @Value("${local.server.port}")
  int port;

  @Value("${server.servlet.context-path}")
  String contextPath;

  @Autowired JdbcTemplate jdbc;

  String clientIp;

  @BeforeEach
  void setUp() {
    ThreadLocalRandom r = ThreadLocalRandom.current();
    // Dải TEST-NET-3 (RFC 5737), không trùng IP thật
    clientIp = "203.0.113." + r.nextInt(1, 255);
    new CommittedTestData(jdbc).deleteSecurityEventsByIp(clientIp);
  }

  @AfterEach
  void cleanUp() {
    new CommittedTestData(jdbc).deleteSecurityEventsByIp(clientIp);
  }

  @Test
  void H1_quaProxyThiGhiIpClientTrongXForwardedFor() throws Exception {
    assertLoggedIp(clientIp, "X-Forwarded-For", clientIp);
  }

  @Test
  void BR13_appQuaCloudflare_ghiIpNguoiDung() throws Exception {
    assertLoggedIp(clientIp, "X-Forwarded-For", clientIp + ", " + CLOUDFLARE);
  }

  @Test
  void BR13_appTuDienIpGia_vanGhiIpThat() throws Exception {
    assertLoggedIp(clientIp, "X-Forwarded-For", "8.8.8.8, " + clientIp + ", " + CLOUDFLARE);
  }

  @Test
  void BR13_webAdminGuiDungKhoa_ghiIpNguoiDung() throws Exception {
    assertLoggedIp(
        clientIp,
        "X-Forwarded-For",
        clientIp + ", " + VERCEL + ", " + CLOUDFLARE,
        ClientIpFilter.FORWARDED_FOR,
        clientIp,
        ClientIpFilter.SECRET,
        SECRET);
  }

  @Test
  void BR13_saiKhoa_khongTinIpTuKhaiTrongHeaderRieng() throws Exception {
    assertLoggedIp(
        clientIp,
        "X-Forwarded-For",
        clientIp + ", " + CLOUDFLARE,
        ClientIpFilter.FORWARDED_FOR,
        "8.8.8.8",
        ClientIpFilter.SECRET,
        "doan-mo");
  }

  private void assertLoggedIp(String expectedIp, String... headers) throws Exception {
    String body =
        """
        {"identifier":"zth1khongtontai","password":"sai",
         "device":{"deviceId":"zth1-%s","platform":"ANDROID"},"attestationToken":"valid"}
        """
            .formatted(System.nanoTime());
    HttpRequest request =
        HttpRequest.newBuilder(URI.create("http://127.0.0.1:" + port + contextPath + "/auth/login"))
            .header("Content-Type", "application/json")
            .headers(headers)
            .POST(HttpRequest.BodyPublishers.ofString(body))
            .build();

    HttpResponse<String> response;
    try (HttpClient client = HttpClient.newHttpClient()) {
      response = client.send(request, HttpResponse.BodyHandlers.ofString());
    }

    // In phản hồi để biết ngay máy chủ nào trả lời khi test rớt
    assertThat(response.statusCode())
        .as("Phản hồi: %s %s", response.headers().map(), response.body())
        .isEqualTo(401);
    assertThat(
            jdbc.queryForObject(
                """
                SELECT count(*) FROM security_event_log
                 WHERE ip_address = ? AND event_type = 'LOGIN_FAILED'
                """,
                Integer.class,
                expectedIp))
        .isEqualTo(1);
  }
}
