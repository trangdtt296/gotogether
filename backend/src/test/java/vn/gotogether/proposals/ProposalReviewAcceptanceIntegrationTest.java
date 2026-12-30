package vn.gotogether.proposals;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.EnumSet;
import java.util.List;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.proposals.dto.request.ProposalDecisionRequest;
import vn.gotogether.proposals.dto.request.ProposalDecisionRequest.ChecklistItem;
import vn.gotogether.proposals.dto.request.ProposalDecisionRequest.Decision;
import vn.gotogether.proposals.dto.response.AdminProposalResponse;
import vn.gotogether.proposals.service.ProposalQueueService;
import vn.gotogether.proposals.service.ProposalReviewService;

/** AT phía máy chủ của ADM-07 trên database thật. Rollback sau test. */
@SpringBootTest
@Transactional
class ProposalReviewAcceptanceIntegrationTest {

  @Autowired ProposalReviewService review;
  @Autowired ProposalQueueService queue;
  @Autowired JdbcTemplate jdbc;

  @Test
  void quyTacChung_ADM06_timKhongDau_theoTenDeXuatVaNguoiGui() {
    long city =
        id(
            "INSERT INTO city (code, name, short_name, created_at)"
                + " VALUES ('ZT-PROPS', 'ZT Search', 'ZT', now()) RETURNING id");
    long sender =
        id(
            "INSERT INTO app_user (username, display_name, status)"
                + " VALUES ('zt_search', 'ZT Đỗ Thuỳ', 'ACTIVE') RETURNING id");
    long proposal = proposal(sender, city, "ZT Ăn phở 100%", "SUBMITTED");

    for (String q :
        List.of("zt an pho", "ZT ĂN PHỞ", "zt do thuy", "zt_search", "pho 100%", "phở 100%")) {
      assertThat(found(q, city)).as(q).containsExactly(proposal);
    }
    for (String q : List.of("zt%pho", "ăn.phở", "ăn phô", "đỗ thuý")) {
      assertThat(found(q, city)).as(q).isEmpty();
    }
  }

  @Test
  void AT_01_ADM07_duyetDeXuatThu5_traoNguoiDanDuong_guiMsg26_01_taoNhiemVuNhap() {
    // DB dev có thể đã chỉnh ngưỡng ở ADM-20
    jdbc.update("UPDATE badge SET rule_threshold = 5, enabled = true WHERE code = 'PATHFINDER'");
    long city =
        id(
            "INSERT INTO city (code, name, short_name, created_at)"
                + " VALUES ('ZT-PROP', 'ZT Proposal', 'ZT', now()) RETURNING id");
    long sender =
        id(
            "INSERT INTO app_user (username, display_name, status)"
                + " VALUES ('zt_sender', 'ZT Người gửi', 'ACTIVE') RETURNING id");
    long admin =
        id(
            "INSERT INTO admin_account (email, full_name, role, status, password_hash)"
                + " VALUES ('zt07@test.invalid', 'ZT Duyệt', 'CONTENT', 'ACTIVE', 'x')"
                + " RETURNING id");
    for (int i = 1; i <= 3; i++) {
      proposal(sender, city, "ZT đã duyệt " + i, "APPROVED");
    }
    long fourth = proposal(sender, city, "ZT đề xuất 4", "SUBMITTED");
    long fifth = proposal(sender, city, "ZT đề xuất 5", "SUBMITTED");

    approve(fourth, admin);
    assertThat(badges(sender)).isEmpty();
    assertThat(badgeNotifications(sender)).isZero();

    Long mission = approve(fifth, admin);

    assertThat(badges(sender)).containsExactly("PATHFINDER");
    assertThat(badgeNotifications(sender)).isEqualTo(1);
    assertThat(
            jdbc.queryForMap(
                "SELECT status, source, title, city_id, proposal_id FROM mission WHERE id = ?",
                mission))
        .containsEntry("status", "DRAFT")
        .containsEntry("source", "PROPOSAL")
        .containsEntry("title", "ZT đề xuất 5")
        .containsEntry("city_id", city)
        .containsEntry("proposal_id", fifth);
    assertThat(
            jdbc.queryForObject(
                "SELECT status FROM mission_proposal WHERE id = ?", String.class, fifth))
        .isEqualTo("APPROVED");
  }

  private List<Long> found(String keyword, long city) {
    return queue.search(0, keyword, city, null, null, null, 1, 20).items().stream()
        .map(AdminProposalResponse::id)
        .toList();
  }

  private Long approve(long proposal, long admin) {
    return review.decide(
        proposal,
        new ProposalDecisionRequest(Decision.APPROVE, null, EnumSet.allOf(ChecklistItem.class)),
        new ProposalReviewService.Actor(admin, "CONTENT", "::1"));
  }

  private long proposal(long user, long city, String title, String status) {
    return id(
        "INSERT INTO mission_proposal (user_id, city_id, title, description, location_type,"
            + " suggested_difficulty, status) VALUES (?, ?, ?, 'x', 'CITY_FREE', 'EASY', ?)"
            + " RETURNING id",
        user,
        city,
        title,
        status);
  }

  private List<String> badges(long user) {
    return jdbc.queryForList(
        "SELECT b.code FROM user_badge u JOIN badge b ON b.id = u.badge_id WHERE u.user_id = ?",
        String.class,
        user);
  }

  private int badgeNotifications(long user) {
    return jdbc.queryForObject(
        "SELECT count(*) FROM notification WHERE user_id = ? AND notif_type = 'MSG-26-01'",
        Integer.class,
        user);
  }

  private long id(String sql, Object... args) {
    return jdbc.queryForObject(sql, Long.class, args);
  }
}
