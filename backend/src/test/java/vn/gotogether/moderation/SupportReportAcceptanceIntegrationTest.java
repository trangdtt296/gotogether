package vn.gotogether.moderation;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyLong;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.startsWith;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.times;
import static org.mockito.Mockito.verify;
import static org.springframework.security.test.web.servlet.setup.SecurityMockMvcConfigurers.springSecurity;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.multipart;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.jayway.jsonpath.JsonPath;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.ThreadLocalRandom;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.context.TestPropertySource;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.context.WebApplicationContext;
import vn.gotogether.moderation.service.SupportReportReplyService;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.NotFoundException;
import vn.gotogether.shared.mail.AppMailSender;
import vn.gotogether.shared.storage.FileStorage;
import vn.gotogether.users.api.AccountPurged;

/**
 * Tiêu chí nghiệm thu phía máy chủ của APP-43. Chạy thật qua API và database {@code
 * gotogether_dev}, mỗi test rollback; kho file là bản giả.
 */
@SpringBootTest
@TestPropertySource(
    properties = "app.users.birth-date-key=dGVzdC1vbmx5LWJpcnRoLWRhdGUta2V5LTMyYnl0ZSE=")
@Transactional
class SupportReportAcceptanceIntegrationTest {

  private static final String PASSWORD = "Matkhau@123";
  private static final String DESCRIPTION = "Đèn ở ngõ vào điểm check-in bị tắt.";
  private static final byte[] JPEG = {(byte) 0xff, (byte) 0xd8, (byte) 0xff, 1, 2, 3};
  private static final byte[] HEIC = {0, 0, 0, 24, 'f', 't', 'y', 'p', 'h', 'e', 'i', 'c'};

  @Autowired WebApplicationContext context;
  @Autowired JdbcTemplate jdbc;
  @Autowired PasswordEncoder passwordEncoder;
  @Autowired SystemParameterApi parameters;
  @Autowired SupportReportReplyService replies;
  @Autowired ApplicationEventPublisher events;
  @MockitoBean AppMailSender mailSender;
  @MockitoBean FileStorage storage;

  MockMvc mvc;
  String token;
  long userId;

  @BeforeEach
  void setUp() throws Exception {
    mvc = MockMvcBuilders.webAppContextSetup(context).apply(springSecurity()).build();
    int n = ThreadLocalRandom.current().nextInt(100_000, 999_999);
    String email = "zt43" + n + "@example.com";
    userId = user("zt43" + n, email);
    String body =
        mvc.perform(
                post("/auth/login")
                    .with(
                        r -> {
                          r.setRemoteAddr("10.97." + (n % 250) + "." + (n / 1000 % 250));
                          return r;
                        })
                    .contentType(MediaType.APPLICATION_JSON)
                    .content(
                        """
                        {"identifier":"%s","password":"%s","restoreAccount":false,
                         "device":{"deviceId":"zt43-%d","deviceName":"Pixel","platform":"ANDROID"},
                         "attestationToken":"valid"}
                        """
                            .formatted(email, PASSWORD, n)))
            .andExpect(status().isOk())
            .andReturn()
            .getResponse()
            .getContentAsString();
    token = JsonPath.read(body, "$.tokens.accessToken");
  }

  // ---------- Gửi báo cáo ----------

  @Test
  void AC_04_APP43_guiBaoCao_luuNoiDungThongTinMayVaAnh() throws Exception {
    long id = created(send("SAFETY", "  " + DESCRIPTION + "  ", UUID.randomUUID(), jpeg(), jpeg()));

    Map<String, Object> row = jdbc.queryForMap("SELECT * FROM moderation_item WHERE id = ?", id);
    assertThat(row)
        .containsEntry("queue", "USER_REPORT")
        .containsEntry("reporter_user_id", userId)
        .containsEntry("category", "SAFETY")
        .containsEntry("description", DESCRIPTION)
        .containsEntry("status", "NEW")
        .containsEntry("app_version", "1.0.0")
        .containsEntry("os_version", "iOS 17.5")
        .containsEntry("device_model", "iPhone 13");
    assertThat(row.get("due_at")).isNotNull();
    assertThat(
            jdbc.queryForList(
                "SELECT file_url FROM moderation_attachment WHERE item_id = ? ORDER BY sort_order",
                String.class,
                id))
        .hasSize(2)
        .allMatch(k -> k.startsWith("support-reports/") && k.endsWith(".jpg"));
    verify(storage, times(2)).save(startsWith("support-reports/"), any(), anyLong(), anyString());
  }

  @Test
  void V_01_APP43_chuaChonHoacDanhMucAnOMvp_traMsg43_06() throws Exception {
    send(null, DESCRIPTION, UUID.randomUUID()).andExpect(code(400, "MSG-43-06"));
    // BR-09
    send("PAYMENT_TICKET", DESCRIPTION, UUID.randomUUID()).andExpect(code(400, "MSG-43-06"));
  }

  @Test
  void V_02_V_03_APP43_moTaSaiDoDai_traMsg43_07_43_08() throws Exception {
    send("OTHER", "   Đèn tối    ", UUID.randomUUID()).andExpect(code(400, "MSG-43-07"));
    send("OTHER", "a".repeat(501), UUID.randomUUID()).andExpect(code(400, "MSG-43-08"));
    send("OTHER", "a".repeat(500), UUID.randomUUID()).andExpect(status().isCreated());
  }

  @Test
  void V_04_APP43_anhSaiDinhDangQuaNangHoacQua3Anh_traMsg43_05() throws Exception {
    send("OTHER", DESCRIPTION, UUID.randomUUID(), photo(HEIC)).andExpect(code(400, "MSG-43-05"));
    byte[] big = new byte[10 * 1024 * 1024 + 1];
    System.arraycopy(JPEG, 0, big, 0, 3);
    send("OTHER", DESCRIPTION, UUID.randomUUID(), photo(big)).andExpect(code(400, "MSG-43-05"));
    send("OTHER", DESCRIPTION, UUID.randomUUID(), jpeg(), jpeg(), jpeg(), jpeg())
        .andExpect(code(400, "MSG-43-05"));
    verify(storage, never()).save(any(), any(), anyLong(), any());
    assertThat(count()).isZero();
  }

  @Test
  void AT_01_APP43_guiLaiSauKhiHetGioCho_khongTaoThemVaKhongTinhThemVaoGioiHan() throws Exception {
    UUID request = UUID.randomUUID();
    long first = created(send("OTHER", DESCRIPTION, request, jpeg()));

    long second = created(send("OTHER", DESCRIPTION, request, jpeg()));

    assertThat(second).isEqualTo(first);
    assertThat(count()).isEqualTo(1);
    verify(storage, times(1)).save(any(), any(), anyLong(), any());
  }

  @Test
  void AT_02_APP43_daGuiDuTrong24Gio_traMsg43_09VaKhongTaoBaoCao() throws Exception {
    int limit = parameters.getInt(ParamKey.COMMUNITY_REPORTS_PER_24H);
    for (int i = 0; i < limit; i++) {
      send("OTHER", DESCRIPTION, UUID.randomUUID()).andExpect(status().isCreated());
    }

    send("OTHER", DESCRIPTION, UUID.randomUUID())
        .andExpect(code(409, "MSG-43-09"))
        .andExpect(jsonPath("$.params.số").value(limit));
    assertThat(count()).isEqualTo(limit);

    // Qua 24 giờ thì gửi tiếp được
    jdbc.update(
        "UPDATE moderation_item SET created_at = created_at - interval '25 hours'"
            + " WHERE reporter_user_id = ?",
        userId);
    send("OTHER", DESCRIPTION, UUID.randomUUID()).andExpect(status().isCreated());
  }

  // ---------- Báo cáo của tôi, phản hồi ----------

  @Test
  void BR_07_APP43_chiThayBaoCaoCuaMinh() throws Exception {
    long other = user("zt43o" + userId, "zt43o" + userId + "@example.com");
    jdbc.update(
        "INSERT INTO moderation_item (queue, reporter_user_id, category, description)"
            + " VALUES ('USER_REPORT', ?, 'OTHER', 'Của người khác')",
        other);
    long mine = created(send("APP_BUG", DESCRIPTION, UUID.randomUUID()));

    mine()
        .andExpect(jsonPath("$.accountCode").value("GT-%06d".formatted(userId)))
        .andExpect(jsonPath("$.items.length()").value(1))
        .andExpect(jsonPath("$.items[0].id").value(mine))
        .andExpect(jsonPath("$.items[0].status").value("NEW"));
  }

  @Test
  void AT_03_APP43_doiVanHanhTraLoi_tatCongTacVanNhanThongBaoVaDocDuocPhanHoi() throws Exception {
    long id = created(send("SAFETY", DESCRIPTION, UUID.randomUUID()));
    mvc.perform(
            put("/app/me/notification-settings")
                .header("Authorization", "Bearer " + token)
                .contentType(MediaType.APPLICATION_JSON)
                .content(
                    """
                    {"newMission":false,"groupActivity":false,"proposalBadgeVoucher":false,
                     "eventTicket":false}"""))
        .andExpect(status().isOk());

    replies.reply(id, "Đội đã báo quản lý sửa đèn.", "zt-admin");

    Map<String, Object> n =
        jdbc.queryForMap(
            "SELECT notif_type, category, body, target_params ->> 'route' AS route"
                + " FROM notification WHERE user_id = ?",
            userId);
    // Nhóm ALWAYS không theo công tắc nào (APP-39 BR-05)
    assertThat(n)
        .containsEntry("notif_type", "MSG-43-10")
        .containsEntry("category", "ALWAYS")
        .containsEntry(
            "body",
            "Đội GoTogether đã trả lời báo cáo “Sự cố an toàn tại địa điểm” của bạn. Bấm để xem.")
        .containsEntry("route", "/settings/support/reports?id=" + id);
    mine()
        .andExpect(jsonPath("$.items[0].status").value("RESPONDED"))
        .andExpect(jsonPath("$.items[0].responseText").value("Đội đã báo quản lý sửa đèn."));
  }

  @Test
  void BR_08_APP43_traLoiSaiDoDaiHoacDaTraLoi_biTuChoi() throws Exception {
    long id = created(send("OTHER", DESCRIPTION, UUID.randomUUID()));

    assertThatThrownBy(() -> replies.reply(id, "Ngắn", "zt-admin"))
        .isInstanceOf(BusinessException.class)
        .hasMessage("MSG-A15-04");
    replies.reply(id, "Đội đã nhận và xử lý xong.", "zt-admin");
    assertThatThrownBy(() -> replies.reply(id, "Đội trả lời thêm lần nữa.", "zt-admin"))
        .isInstanceOf(NotFoundException.class);
  }

  @Test
  void BR_10_APP43_xoaTaiKhoan_xoaAnhThongTinMayVaLienKet_giuNoiDung() throws Exception {
    long id = created(send("OTHER", DESCRIPTION, UUID.randomUUID(), jpeg()));

    events.publishEvent(new AccountPurged(userId, "x@example.com"));

    Map<String, Object> row = jdbc.queryForMap("SELECT * FROM moderation_item WHERE id = ?", id);
    assertThat(row)
        .containsEntry("reporter_user_id", null)
        .containsEntry("app_version", null)
        .containsEntry("os_version", null)
        .containsEntry("device_model", null)
        .containsEntry("client_request_id", null)
        .containsEntry("category", "OTHER")
        .containsEntry("description", DESCRIPTION);
    assertThat(
            jdbc.queryForObject(
                "SELECT count(*) FROM moderation_attachment WHERE item_id = ?", Integer.class, id))
        .isZero();
    // Vẫn trả lời được, không có ai để gửi thông báo
    replies.reply(id, "Đội đã xử lý xong việc này.", "zt-admin");
  }

  // ---------- Dữ liệu mẫu ----------

  private long user(String username, String email) {
    return jdbc.queryForObject(
        """
        INSERT INTO app_user (username, email, email_normalized, password_hash, status)
        VALUES (?, ?, ?, ?, 'ACTIVE') RETURNING id
        """,
        Long.class,
        username,
        email,
        email,
        passwordEncoder.encode(PASSWORD));
  }

  private int count() {
    return jdbc.queryForObject(
        "SELECT count(*) FROM moderation_item WHERE reporter_user_id = ?", Integer.class, userId);
  }

  private static MockMultipartFile jpeg() {
    return photo(JPEG);
  }

  private static MockMultipartFile photo(byte[] content) {
    return new MockMultipartFile("photos", "photo.jpg", "image/jpeg", content);
  }

  private ResultActions send(
      String category, String description, UUID request, MockMultipartFile... photos)
      throws Exception {
    var builder = multipart("/app/support-reports");
    for (MockMultipartFile p : photos) {
      builder.file(p);
    }
    builder
        .param("requestId", request.toString())
        .param("description", description)
        .param("appVersion", "1.0.0")
        .param("osVersion", "iOS 17.5")
        .param("deviceModel", "iPhone 13")
        .header("Authorization", "Bearer " + token);
    if (category != null) {
      builder.param("category", category);
    }
    return mvc.perform(builder);
  }

  private static long created(ResultActions result) throws Exception {
    String body =
        result.andExpect(status().isCreated()).andReturn().getResponse().getContentAsString();
    return ((Number) JsonPath.read(body, "$.id")).longValue();
  }

  private ResultActions mine() throws Exception {
    return mvc.perform(get("/app/support-reports").header("Authorization", "Bearer " + token))
        .andExpect(status().isOk());
  }

  private static org.springframework.test.web.servlet.ResultMatcher code(int status, String code) {
    return result -> {
      status().is(status).match(result);
      jsonPath("$.code").value(code).match(result);
    };
  }
}
