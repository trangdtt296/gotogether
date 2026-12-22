package vn.gotogether.auth;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.doThrow;
import static org.mockito.Mockito.timeout;
import static org.mockito.Mockito.verify;
import static org.springframework.security.test.web.servlet.setup.SecurityMockMvcConfigurers.springSecurity;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.util.concurrent.ThreadLocalRandom;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.mail.MailSendException;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.web.context.WebApplicationContext;
import vn.gotogether.shared.mail.AppMailSender;
import vn.gotogether.support.CommittedTestData;

/**
 * Email cảnh báo khóa tạm (APP-03 BR-05) gửi <b>sau khi</b> giao dịch đăng nhập commit. Không chạy
 * trong {@code @Transactional} để giao dịch commit thật; dữ liệu được dọn ở {@link #cleanUp()}.
 */
@SpringBootTest
class LockAlertAfterCommitIntegrationTest {

  private static final String PASSWORD = "Matkhau@123";

  @Autowired WebApplicationContext context;
  @Autowired JdbcTemplate jdbc;
  @Autowired PasswordEncoder passwordEncoder;
  @MockitoBean AppMailSender mailSender;

  MockMvc mvc;
  CommittedTestData data;
  String prefix;
  String ip;

  @BeforeEach
  void setUp() {
    mvc = MockMvcBuilders.webAppContextSetup(context).apply(springSecurity()).build();
    data = new CommittedTestData(jdbc);
    int n = ThreadLocalRandom.current().nextInt(100_000, 999_999);
    prefix = "zth2" + n;
    ip = "10.82." + (n % 250) + "." + (n / 1000 % 250);
  }

  @AfterEach
  void cleanUp() {
    data.deleteByPrefix(prefix);
    data.deleteSecurityEventsByIp(ip);
  }

  private long createUser(String username) {
    return jdbc.queryForObject(
        """
        INSERT INTO app_user (username, email, email_normalized, password_hash, status)
        VALUES (?, ?, ?, ?, 'ACTIVE') RETURNING id
        """,
        Long.class,
        username,
        username + "@example.com",
        username + "@example.com",
        passwordEncoder.encode(PASSWORD));
  }

  private ResultActions wrongPassword(String username) throws Exception {
    String body =
        """
        {"identifier":"%s","password":"sai",
         "device":{"deviceId":"%s","platform":"ANDROID"},"attestationToken":"valid"}
        """
            .formatted(username, prefix + "-device");
    return mvc.perform(
        post("/auth/login")
            .with(
                r -> {
                  r.setRemoteAddr(ip);
                  return r;
                })
            .contentType(MediaType.APPLICATION_JSON)
            .content(body));
  }

  @Test
  void APP03_BR05_khoaTamThiGuiEmailSauKhiCommit() throws Exception {
    String username = prefix + "_a";
    createUser(username);
    for (int i = 0; i < 4; i++) {
      wrongPassword(username);
    }
    wrongPassword(username).andExpect(status().isLocked());

    verify(mailSender, timeout(5_000))
        .send(eq(username + "@example.com"), anyString(), anyString());
  }

  @Test
  void APP03_BR05_smtpLoiVanLuuKhoaTam_khongTra500() throws Exception {
    doThrow(new MailSendException("smtp down"))
        .when(mailSender)
        .send(anyString(), anyString(), anyString());
    String username = prefix + "_b";
    long id = createUser(username);
    for (int i = 0; i < 4; i++) {
      wrongPassword(username);
    }

    wrongPassword(username)
        .andExpect(status().isLocked())
        .andExpect(jsonPath("$.code").value("MSG-03-04"));

    // Bộ đếm và thời điểm khóa đã được lưu dù SMTP lỗi
    assertThat(
            jdbc.queryForObject(
                "SELECT failed_password_count FROM app_user WHERE id = ?", Integer.class, id))
        .isEqualTo(5);
    assertThat(
            jdbc.queryForObject(
                "SELECT password_locked_until > now() FROM app_user WHERE id = ?",
                Boolean.class,
                id))
        .isTrue();
    verify(mailSender, timeout(5_000)).send(anyString(), anyString(), anyString());
  }
}
