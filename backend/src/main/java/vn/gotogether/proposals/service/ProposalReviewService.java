package vn.gotogether.proposals.service;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.Set;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.context.event.EventListener;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.missions.api.MissionDraftApi;
import vn.gotogether.missions.api.MissionScheduleChanged;
import vn.gotogether.proposals.api.ProposalApproved;
import vn.gotogether.proposals.dto.request.ProposalDecisionRequest;
import vn.gotogether.proposals.dto.request.ProposalDecisionRequest.ChecklistItem;
import vn.gotogether.proposals.dto.response.ProposalReviewResponse;
import vn.gotogether.proposals.repository.ProposalReviewRepository;
import vn.gotogether.proposals.repository.ProposalReviewRepository.Locked;
import vn.gotogether.shared.audit.AdminAuditLogger;
import vn.gotogether.shared.error.ApiException;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.ErrorCode;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.shared.error.NotFoundException;

/** ADM-07 Duyệt đề xuất. */
@Slf4j
@Service
@RequiredArgsConstructor
public class ProposalReviewService {

  private static final int NOTE_MIN = 10;
  private static final int NOTE_MAX = 300;

  /** Màn duyệt báo còn mở mỗi 30 giây; quá 2 phút không báo thì coi như đã đóng. */
  static final Duration HOLD_TIMEOUT = Duration.ofMinutes(2);

  private final ProposalReviewRepository repository;
  private final ProposalNotifier notifier;
  private final MissionDraftApi missions;
  private final AdminAuditLogger audit;
  private final ApplicationEventPublisher events;
  private final Clock clock;

  /** Người thao tác, ghi vào nhật ký quản trị (ADM-25). */
  public record Actor(long adminId, String role, String ipAddress) {}

  /** Mở hoặc báo còn đang mở: giữ đánh dấu nếu chưa ai giữ (ADM-06 BR-03). */
  @Transactional
  public ProposalReviewResponse open(long proposalId, long adminId) {
    Instant now = Instant.now(clock);
    repository.hold(proposalId, adminId, now, now.minus(HOLD_TIMEOUT));
    return repository
        .find(proposalId, adminId, now.minus(HOLD_TIMEOUT))
        .orElseThrow(() -> new NotFoundException("Đề xuất không còn."));
  }

  @Transactional
  public void close(long proposalId, long adminId) {
    repository.release(proposalId, adminId);
  }

  /**
   * AC-01, A1–A3.
   *
   * @return nhiệm vụ Nháp vừa tạo khi Duyệt, {@code null} với quyết định khác
   */
  @Transactional
  public Long decide(long proposalId, ProposalDecisionRequest request, Actor actor) {
    String status =
        switch (request.decision()) {
          case APPROVE -> "APPROVED";
          case NEEDS_INFO -> "NEEDS_INFO";
          case REJECT -> "REJECTED";
        };
    boolean approve = "APPROVED".equals(status);
    String note = approve || request.note() == null ? null : request.note().strip();
    // V-01 (BR-02), E1
    if (!approve && (note == null || note.length() < NOTE_MIN || note.length() > NOTE_MAX)) {
      throw new BusinessException(MsgCode.MSG_A07_01);
    }
    // V-02
    Set<ChecklistItem> checked = request.checklist();
    if (approve && (checked == null || checked.size() < ChecklistItem.values().length)) {
      throw new BusinessException(MsgCode.MSG_A07_04);
    }

    Instant now = Instant.now(clock);
    Locked p =
        repository
            .lock(proposalId, actor.adminId(), now.minus(HOLD_TIMEOUT))
            .orElseThrow(() -> new NotFoundException("Đề xuất không còn."));
    // V-03, BR-01, E2
    if (!"SUBMITTED".equals(p.status())) {
      boolean bySender = p.decidedBy() == null || "WITHDRAWN".equals(p.status());
      throw new BusinessException(MsgCode.MSG_A07_02, HttpStatus.CONFLICT)
          .param("Tên", bySender ? "Người gửi" : repository.adminName(p.decidedBy()))
          .param("trạng thái", ProposalNotifier.label(p.status()));
    }
    // ADM-06 BR-03: chỉ một người xử lý tại một thời điểm
    if (p.holderId() != null) {
      throw new ApiException(
          ErrorCode.CONFLICT,
          repository.adminName(String.valueOf(p.holderId())) + " đang xử lý đề xuất này.");
    }

    String adminId = String.valueOf(actor.adminId());
    Long missionId =
        approve
            ? missions.createFromProposal(
                new MissionDraftApi.ProposalDraft(
                    p.id(),
                    p.cityId(),
                    p.title(),
                    p.description(),
                    p.free(),
                    p.latitude(),
                    p.longitude(),
                    p.address(),
                    p.difficulty(),
                    p.showName()),
                adminId)
            : null;
    repository.decide(p.id(), status, note, missionId, adminId, now);
    repository.addHistory(p.id(), p.status(), status, note, "ADMIN", adminId, now);
    // BR-05
    audit.log(
        adminId,
        actor.role(),
        actor.ipAddress(),
        "PROPOSAL_" + status,
        "PROPOSAL",
        String.valueOf(p.id()),
        p.title() + (note == null ? "" : " – " + note));
    notifier.statusChanged(p.userId(), p.id(), p.title(), status);
    if (approve) {
      events.publishEvent(new ProposalApproved(p.userId()));
    }
    // Mục 12
    log.info("event=proposal_decision decision={}", request.decision());
    return missionId;
  }

  /** BR-03, QĐ-58: xếp lịch ở ADM-05 thì thành "Đã lên lịch"; gỡ hết thì về "Đã duyệt". */
  @EventListener
  @Transactional
  public void onScheduleChanged(MissionScheduleChanged event) {
    Instant now = Instant.now(clock);
    for (var p : repository.outOfSync(event.missionIds())) {
      String from = "SCHEDULED".equals(p.status()) ? "APPROVED" : "SCHEDULED";
      repository.setStatus(p.proposalId(), p.status(), now);
      repository.addHistory(p.proposalId(), from, p.status(), null, "SYSTEM", null, now);
      notifier.statusChanged(p.userId(), p.proposalId(), p.title(), p.status());
    }
  }
}
