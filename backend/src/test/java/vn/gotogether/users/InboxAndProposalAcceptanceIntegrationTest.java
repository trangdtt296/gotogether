package vn.gotogether.users;

import static org.springframework.security.test.web.servlet.setup.SecurityMockMvcConfigurers.springSecurity;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.jayway.jsonpath.JsonPath;
import jakarta.persistence.EntityManager;
import java.time.ZoneId;
import java.util.concurrent.ThreadLocalRandom;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.context.TestPropertySource;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.context.WebApplicationContext;
import vn.gotogether.shared.mail.AppMailSender;

/**
 * Tiêu chí nghiệm thu phía máy chủ của APP-39 (hộp thông báo) và APP-44 (chi tiết đề xuất). Chạy
 * thật qua API và database {@code gotogether_dev}, mỗi test rollback.
 */
@SpringBootTest
@TestPropertySource(
    properties = "app.users.birth-date-key=dGVzdC1vbmx5LWJpcnRoLWRhdGUta2V5LTMyYnl0ZSE=")
@Transactional
class InboxAndProposalAcceptanceIntegrationTest {

  private static final String PASSWORD = "Matkhau@123";
  private static final ZoneId VN = ZoneId.of("Asia/Ho_Chi_Minh");

  @Autowired WebApplicationContext context;
  @Autowired JdbcTemplate jdbc;
  @Autowired EntityManager em;
  @Autowired PasswordEncoder passwordEncoder;
  @MockitoBean AppMailSender mailSender;

  MockMvc mvc;
  String token;
  long userId;
  long cityId;

  @BeforeEach
  void setUp() throws Exception {
    mvc = MockMvcBuilders.webAppContextSetup(context).apply(springSecurity()).build();
    int n = ThreadLocalRandom.current().nextInt(100_000, 999_999);
    String email = "zth8" + n + "@example.com";
    userId =
        jdbc.queryForObject(
            """
            INSERT INTO app_user (username, email, email_normalized, password_hash, status)
            VALUES (?, ?, ?, ?, 'ACTIVE') RETURNING id
            """,
            Long.class,
            "zth8" + n,
            email,
            email,
            passwordEncoder.encode(PASSWORD));
    cityId =
        jdbc.queryForObject(
            "INSERT INTO city (code, name, short_name, created_at)"
                + " VALUES (?, 'ZT Profile', 'ZP', now()) RETURNING id",
            Long.class,
            "ZP" + n);
    String body =
        mvc.perform(
                post("/auth/login")
                    .with(
                        r -> {
                          r.setRemoteAddr("10.98." + (n % 250) + "." + (n / 1000 % 250));
                          return r;
                        })
                    .contentType(MediaType.APPLICATION_JSON)
                    .content(
                        """
                        {"identifier":"%s","password":"%s","restoreAccount":false,
                         "device":{"deviceId":"zth8-%d","deviceName":"Pixel","platform":"ANDROID"},
                         "attestationToken":"valid"}
                        """
                            .formatted(email, PASSWORD, n)))
            .andExpect(status().isOk())
            .andReturn()
            .getResponse()
            .getContentAsString();
    token = JsonPath.read(body, "$.tokens.accessToken");
  }

  private void notification(String category, int daysAgo, String body) {
    jdbc.update(
        """
        INSERT INTO notification (user_id, notif_type, category, title, body, created_at)
        VALUES (?, 'MSG-TEST', ?, 'Tiêu đề', ?, now() - make_interval(days => ?))
        """,
        userId,
        category,
        body,
        daysAgo);
  }

  private ResultActions inbox() throws Exception {
    return mvc.perform(get("/app/me/notifications").header("Authorization", "Bearer " + token));
  }

  // ---------- APP-39 ----------

  @Test
  void AT_14_APP39_thongBaoCuHon90Ngay_khongConTrongDanhSach() throws Exception {
    notification("ALWAYS", 91, "Quá cũ");
    notification("ALWAYS", 1, "Còn mới");

    inbox()
        .andExpect(status().isOk())
        .andExpect(jsonPath("$.items.length()").value(1))
        .andExpect(jsonPath("$.items[0].body").value("Còn mới"));
  }

  @Test
  void AT_13_APP39_tatCongTacHoatDongNhom_thongBaoVanLuuVaHienTrongHop() throws Exception {
    mvc.perform(
            put("/app/me/notification-settings")
                .header("Authorization", "Bearer " + token)
                .contentType(MediaType.APPLICATION_JSON)
                .content(
                    """
                    {"newMission":true,"groupActivity":false,"proposalBadgeVoucher":true,
                     "eventTicket":true}"""))
        .andExpect(status().isOk());
    notification("GROUP_ACTIVITY", 0, "Có người vào nhóm");

    inbox()
        .andExpect(jsonPath("$.items.length()").value(1))
        .andExpect(jsonPath("$.items[0].body").value("Có người vào nhóm"))
        .andExpect(jsonPath("$.unreadCount").value(1));
  }

  @Test
  void AT_APP39_moiLanTai30ThongBao_conNuaThiHasMore() throws Exception {
    for (int i = 0; i < 35; i++) {
      notification("ALWAYS", 0, "Thông báo " + i);
    }

    String first =
        inbox()
            .andExpect(jsonPath("$.items.length()").value(30))
            .andExpect(jsonPath("$.hasMore").value(true))
            .andReturn()
            .getResponse()
            .getContentAsString();
    long last = ((Number) JsonPath.read(first, "$.items[29].id")).longValue();

    mvc.perform(
            get("/app/me/notifications")
                .param("before", String.valueOf(last))
                .header("Authorization", "Bearer " + token))
        .andExpect(jsonPath("$.items.length()").value(5))
        .andExpect(jsonPath("$.hasMore").value(false));
  }

  // ---------- APP-44 ----------

  private long proposal(long owner) {
    return jdbc.queryForObject(
        """
        INSERT INTO mission_proposal (user_id, city_id, title, description, location_type, status)
        VALUES (?, ?, 'Cafe sách', 'Mô tả', 'CITY_FREE', 'REJECTED') RETURNING id
        """,
        Long.class,
        owner,
        cityId);
  }

  @Test
  void AT_11_APP44_deXuatCuaNguoiKhac_mayChuKhongTraNoiDung() throws Exception {
    long otherUser =
        jdbc.queryForObject(
            "INSERT INTO app_user (username, status) VALUES (?, 'ACTIVE') RETURNING id",
            Long.class,
            "zth8other" + ThreadLocalRandom.current().nextInt(100_000, 999_999));
    long theirs = proposal(otherUser);
    long mine = proposal(userId);

    mvc.perform(get("/app/proposals/" + theirs).header("Authorization", "Bearer " + token))
        .andExpect(status().isNotFound());
    mvc.perform(get("/app/proposals/" + mine).header("Authorization", "Bearer " + token))
        .andExpect(status().isOk());
  }

  @Test
  void AT_10_APP44_deXuatDaXoa_tra404() throws Exception {
    mvc.perform(get("/app/proposals/999999999").header("Authorization", "Bearer " + token))
        .andExpect(status().isNotFound());
  }
}
