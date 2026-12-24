package vn.gotogether.moderation;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyLong;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.contains;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.ArgumentMatchers.startsWith;
import static org.mockito.Mockito.timeout;
import static org.mockito.Mockito.verify;
import static org.springframework.security.test.web.servlet.setup.SecurityMockMvcConfigurers.springSecurity;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.multipart;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.util.Map;
import java.util.UUID;
import java.util.concurrent.ThreadLocalRandom;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.context.transaction.TestTransaction;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.context.WebApplicationContext;
import vn.gotogether.moderation.dto.request.ModerationDecisionRequest;
import vn.gotogether.moderation.dto.request.ModerationDecisionRequest.Action;
import vn.gotogether.moderation.repository.PhotoRemovalRequestRepository;
import vn.gotogether.moderation.service.ModerationReviewService;
import vn.gotogether.moderation.service.ModerationReviewService.Actor;
import vn.gotogether.moderation.service.SupportReportReplyService;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.mail.AppMailSender;
import vn.gotogether.shared.storage.FileStorage;

/** Yêu cầu gỡ ảnh gửi từ trang công khai (ADM-24 A1) và cách ADM-15 trả lời. */
@SpringBootTest
@Transactional
class PhotoRemovalRequestIntegrationTest {

  private static final String DESCRIPTION = "Tôi có mặt trong ảnh ở Hồ Gươm ngày 20/12.";
  private static final byte[] JPEG = {(byte) 0xff, (byte) 0xd8, (byte) 0xff, 1, 2, 3};

  @Autowired WebApplicationContext context;
  @Autowired JdbcTemplate jdbc;
  @Autowired ModerationReviewService reviews;
  @Autowired SupportReportReplyService replies;
  @Autowired PhotoRemovalRequestRepository requests;
  @MockitoBean AppMailSender mailSender;
  @MockitoBean FileStorage storage;

  MockMvc mvc;
  String email;
  String ip;

  @BeforeEach
  void setUp() {
    mvc = MockMvcBuilders.webAppContextSetup(context).apply(springSecurity()).build();
    int n = ThreadLocalRandom.current().nextInt(100_000, 999_999);
    email = "zt24r" + n + "@example.com";
    ip = "10.96." + (n % 250) + "." + (n / 1000 % 250);
  }

  @Test
  void A1_ADM24_vaoHangChoGoAnh_han7NgayLamViec_kemAnh() throws Exception {
    UUID requestId = UUID.randomUUID();
    send(requestId, " " + email.toUpperCase() + " ", DESCRIPTION, JPEG)
        .andExpect(status().isNoContent());
    // Gửi lại cùng mã: không tạo thêm
    send(requestId, email, DESCRIPTION).andExpect(status().isNoContent());

    Map<String, Object> row = row();
    assertThat(row)
        .containsEntry("queue", "PHOTO_REMOVAL")
        .containsEntry("status", "NEW")
        .containsEntry("description", DESCRIPTION)
        .containsEntry("reporter_ip", ip)
        .containsEntry("reporter_user_id", null)
        .containsEntry("category", null);
    assertThat(
            jdbc.queryForObject(
                "SELECT due_at - created_at >= interval '9 days' FROM moderation_item WHERE id = ?",
                Boolean.class,
                row.get("id")))
        .isTrue();
    verify(storage).save(startsWith("support-reports/"), any(), anyLong(), eq("image/jpeg"));
  }

  @Test
  void V_ADM24_emailMoTaAnhSai() throws Exception {
    send(UUID.randomUUID(), "abc", DESCRIPTION)
        .andExpect(status().isBadRequest())
        .andExpect(jsonPath("$.code").value("MSG-48-02"));
    send(UUID.randomUUID(), email, "ngắn")
        .andExpect(status().isBadRequest())
        .andExpect(jsonPath("$.code").value("MSG-43-07"));
    send(UUID.randomUUID(), email, DESCRIPTION, new byte[] {1, 2, 3})
        .andExpect(status().isBadRequest())
        .andExpect(jsonPath("$.code").value("MSG-43-05"));
  }

  @Test
  void BR_06_ADM24_quaGioiHanTheoEmail() throws Exception {
    for (int i = 0; i < 5; i++) {
      send(UUID.randomUUID(), email, DESCRIPTION).andExpect(status().isNoContent());
    }
    send(UUID.randomUUID(), email, DESCRIPTION)
        .andExpect(status().isTooManyRequests())
        .andExpect(jsonPath("$.code").value("MSG-A24-05"));
  }

  @Test
  void BR_06_ADM24_quaGioiHanTheoIp() throws Exception {
    for (int i = 0; i < 20; i++) {
      send(UUID.randomUUID(), i + email, DESCRIPTION).andExpect(status().isNoContent());
    }
    send(UUID.randomUUID(), email, DESCRIPTION)
        .andExpect(status().isTooManyRequests())
        .andExpect(jsonPath("$.code").value("MSG-A24-05"));
  }

  @Test
  void V_01_ADM15_yeuCauTuTrangCongKhai_batBuocTraLoi() throws Exception {
    send(UUID.randomUUID(), email, DESCRIPTION);
    long id = (long) row().get("id");
    Long adminId =
        jdbc.queryForObject(
            "INSERT INTO admin_account (email, full_name, role, status)"
                + " VALUES (?, 'ZT', 'ADMIN', 'ACTIVE') RETURNING id",
            Long.class,
            "admin-" + email);
    Actor actor = new Actor(adminId, "ADMIN", ip);

    assertThat(reviews.open(id, adminId).reporterEmail()).isEqualTo(email);
    assertThatThrownBy(
            () ->
                reviews.decide(
                    id, new ModerationDecisionRequest(Action.DISMISS, null, null), actor))
        .isInstanceOf(BusinessException.class);
    assertThat(
            reviews
                .decide(
                    id,
                    new ModerationDecisionRequest(
                        Action.DISMISS, null, "Ảnh này đã được gỡ khỏi album."),
                    actor)
                .status())
        .isEqualTo("RESPONDED");
  }

  @Test
  void A4_ADM15_traLoiQuaEmailSauKhiLuu() throws Exception {
    send(UUID.randomUUID(), email, DESCRIPTION);
    long id = (long) row().get("id");
    replies.reply(id, "Ảnh đã được gỡ khỏi album nhóm.", "1");
    TestTransaction.flagForCommit();
    TestTransaction.end();
    try {
      verify(mailSender, timeout(5000))
          .send(eq(email), anyString(), contains("Ảnh đã được gỡ khỏi album nhóm."));
    } finally {
      jdbc.update("DELETE FROM moderation_item WHERE id = ?", id);
    }
  }

  @Test
  void BR_04_ADM24_qua90NgayXoaEmailVaIp_chuaXuLyThiGiu() throws Exception {
    send(UUID.randomUUID(), email, DESCRIPTION);
    long id = (long) row().get("id");
    jdbc.update(
        "UPDATE moderation_item SET created_at = now() - interval '91 days' WHERE id = ?", id);
    requests.clearDueContacts(90);
    assertThat(row()).containsEntry("reporter_ip", ip);

    jdbc.update("UPDATE moderation_item SET status = 'CLOSED' WHERE id = ?", id);
    requests.clearDueContacts(90);
    assertThat(
            jdbc.queryForMap(
                "SELECT reporter_email, reporter_ip FROM moderation_item WHERE id = ?", id))
        .containsEntry("reporter_email", null)
        .containsEntry("reporter_ip", null);
  }

  private Map<String, Object> row() {
    return jdbc.queryForMap("SELECT * FROM moderation_item WHERE reporter_email = ?", email);
  }

  private ResultActions send(UUID requestId, String address, String description, byte[]... photos)
      throws Exception {
    var request = multipart("/public/photo-removal-requests");
    for (byte[] photo : photos) {
      request.file(new MockMultipartFile("photos", "anh.jpg", "image/jpeg", photo));
    }
    request
        .param("requestId", requestId.toString())
        .param("email", address)
        .param("description", description)
        .with(
            r -> {
              r.setRemoteAddr(ip);
              return r;
            });
    return mvc.perform(request);
  }
}
