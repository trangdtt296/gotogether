package vn.gotogether.settings.service;

import java.time.Clock;
import java.time.Instant;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.Optional;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.settings.api.LegalContentFormat;
import vn.gotogether.settings.api.LegalDocumentAdminApi;
import vn.gotogether.settings.api.LegalDocumentType;
import vn.gotogether.settings.domain.LegalDocumentDraft;
import vn.gotogether.settings.domain.LegalDocumentVersion;
import vn.gotogether.settings.repository.LegalDocumentDraftRepository;
import vn.gotogether.settings.repository.LegalDocumentVersionRepository;
import vn.gotogether.shared.analytics.ServerEvents;
import vn.gotogether.shared.audit.AdminAuditLogger;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.shared.error.NotFoundException;

/** Cài đặt {@link LegalDocumentAdminApi} (ADM-26). */
@Service
@RequiredArgsConstructor
class LegalDocumentPublishService implements LegalDocumentAdminApi {

  static final String ACTION_PUBLISH = "LEGAL_DOCUMENT_PUBLISH";
  static final String ACTION_CANCEL = "LEGAL_DOCUMENT_CANCEL";
  static final String TARGET_TYPE = "LEGAL_DOCUMENT_VERSION";

  /** V-01: tóm tắt thay đổi 10–300 ký tự khi bắt đồng ý lại (300 = độ dài cột). */
  static final int SUMMARY_MIN = 10;

  static final int SUMMARY_MAX = 300;

  private static final DateTimeFormatter DATE_TIME =
      DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");

  private final LegalDocumentVersionRepository versions;
  private final LegalDocumentDraftRepository drafts;
  private final AdminAuditLogger auditLogger;
  private final Clock clock;

  @Override
  @Transactional(readOnly = true)
  public List<VersionView> versions(LegalDocumentType type) {
    Instant now = Instant.now(clock);
    List<LegalDocumentVersion> all =
        versions.findByDocTypeOrderByVersionNoDescVersionMinorDesc(type);
    // BR-01: phiên bản đang hiệu lực = mới nhất đã tới giờ; các bản cũ hơn đã hết hiệu lực
    Long activeId =
        all.stream()
            .filter(v -> !v.getEffectiveAt().isAfter(now))
            .findFirst()
            .map(LegalDocumentVersion::getId)
            .orElse(null);
    return all.stream().map(v -> toView(v, statusOf(v, now, activeId))).toList();
  }

  @Override
  @Transactional(readOnly = true)
  public List<DraftView> drafts(LegalDocumentType type) {
    return drafts.findByDocTypeOrderByUpdatedAtDescIdDesc(type).stream()
        .map(LegalDocumentPublishService::toView)
        .toList();
  }

  @Override
  @Transactional
  public DraftView saveDraft(Long draftId, DraftInput input) {
    String summary = strip(input.changeSummary());
    // Bản nháp lưu dở được; chỉ chặn tóm tắt quá độ dài cột (V-01)
    if (summary.length() > SUMMARY_MAX) {
      throw new BusinessException(MsgCode.MSG_A26_02);
    }
    LegalDocumentDraft draft =
        draftId == null ? new LegalDocumentDraft() : findDraft(input.type(), draftId);
    draft.setDocType(input.type());
    draft.setContent(LegalHtml.sanitize(input.content()));
    draft.setChangeSummary(summary.isEmpty() ? null : summary);
    draft.setEffectiveAt(input.effectiveAt());
    draft.setRequireReconsent(input.requireReconsent());
    return toView(drafts.saveAndFlush(draft));
  }

  @Override
  @Transactional
  public void deleteDraft(LegalDocumentType type, long draftId) {
    drafts.delete(findDraft(type, draftId));
  }

  @Override
  @Transactional
  public VersionView publish(NewVersion input, Actor actor) {
    Instant now = Instant.now(clock);
    String content = LegalHtml.sanitize(input.content());
    String summary = strip(input.changeSummary());
    Optional<LegalDocumentDraft> draft =
        Optional.ofNullable(input.draftId()).map(id -> findDraft(input.type(), id));

    // V-01: có nội dung; tóm tắt 10–300 ký tự khi bắt đồng ý lại (hiện trong MSG-03-13)
    boolean summaryInvalid =
        summary.length() > SUMMARY_MAX
            || (input.requireReconsent() && summary.length() < SUMMARY_MIN);
    if (LegalHtml.isBlank(content) || summaryInvalid) {
      throw new BusinessException(MsgCode.MSG_A26_02);
    }
    // V-02 (E2): thời điểm hiệu lực ở tương lai
    if (input.effectiveAt() == null || !input.effectiveAt().isAfter(now)) {
      throw new BusinessException(MsgCode.MSG_A26_03);
    }

    Optional<LegalDocumentVersion> latest =
        versions.findFirstByDocTypeOrderByVersionNoDescVersionMinorDesc(input.type());
    // BR-01: hiệu lực sau phiên bản mới nhất (kể cả bản đã lên lịch) để luôn có đúng 1 phiên bản
    // đang hiệu lực và thứ tự hiệu lực trùng thứ tự số phiên bản
    if (latest.isPresent() && !input.effectiveAt().isAfter(latest.get().getEffectiveAt())) {
      throw new BusinessException(MsgCode.MSG_A26_04)
          .param("x", latest.get().label())
          .param("thời điểm", format(latest.get().getEffectiveAt()));
    }

    int[] next =
        LegalDocumentAdminApi.nextVersion(
            latest.map(LegalDocumentVersion::getVersionNo).orElse(null),
            latest.map(LegalDocumentVersion::getVersionMinor).orElse(null),
            input.requireReconsent());
    LegalDocumentVersion v = new LegalDocumentVersion();
    v.setDocType(input.type());
    v.setVersionNo(next[0]);
    v.setVersionMinor(next[1]);
    v.setContent(content);
    v.setContentFormat(LegalContentFormat.HTML);
    v.setChangeSummary(summary.isEmpty() ? null : summary);
    v.setEffectiveAt(input.effectiveAt());
    v.setRequireReconsent(input.requireReconsent());
    v.setPublishedAt(now);
    v.setPublishedBy(String.valueOf(actor.accountId()));
    versions.saveAndFlush(v);
    // Đăng xong thì bản nháp không còn
    draft.ifPresent(drafts::delete);

    // BR-04: nhật ký quản trị (ADM-25)
    auditLogger.log(
        String.valueOf(actor.accountId()),
        actor.role(),
        actor.ipAddress(),
        ACTION_PUBLISH,
        TARGET_TYPE,
        String.valueOf(v.getId()),
        "%s %s, hiệu lực %s, bắt đồng ý lại: %s"
            .formatted(
                input.type(),
                v.label(),
                format(v.getEffectiveAt()),
                v.isRequireReconsent() ? "có" : "không"));
    // Sự kiện đo lường terms_publish (ADM-26 mục 12): văn bản, có bắt đồng ý lại
    ServerEvents.record("terms_publish", "doc", input.type(), "reconsent", v.isRequireReconsent());

    return toView(v, VersionStatus.SCHEDULED);
  }

  @Override
  @Transactional
  public CancelResult cancel(LegalDocumentType type, long versionId, Actor actor) {
    Instant now = Instant.now(clock);
    LegalDocumentVersion v =
        versions
            .findById(versionId)
            .filter(found -> found.getDocType() == type)
            .orElseThrow(() -> new NotFoundException("Không có phiên bản " + versionId));
    // Khóa phiên bản mới nhất: chặn đăng / hủy cùng lúc
    LegalDocumentVersion latest =
        versions.findFirstByDocTypeOrderByVersionNoDescVersionMinorDesc(type).orElseThrow();
    // Chỉ hủy bản mới nhất chưa tới giờ hiệu lực: chưa ai đồng ý, và không để lại bản phụ dựa trên
    // bản đã hủy (vd hủy 2.0 mà giữ 2.1 thì 2.1 có hiệu lực mà không hỏi đồng ý lại)
    if (!latest.getId().equals(v.getId()) || !v.getEffectiveAt().isAfter(now)) {
      throw new BusinessException(MsgCode.MSG_A26_07, HttpStatus.CONFLICT);
    }

    // Giữ nội dung thành bản nháp để sửa và đăng lại
    LegalDocumentDraft draft = new LegalDocumentDraft();
    draft.setDocType(type);
    draft.setContent(
        v.getContentFormat() == LegalContentFormat.HTML
            ? v.getContent()
            : LegalHtml.fromText(v.getContent()));
    draft.setChangeSummary(v.getChangeSummary());
    draft.setEffectiveAt(v.getEffectiveAt());
    draft.setRequireReconsent(v.isRequireReconsent());
    drafts.save(draft);
    versions.delete(v);
    versions.flush();

    // BR-04: nhật ký quản trị (ADM-25)
    auditLogger.log(
        String.valueOf(actor.accountId()),
        actor.role(),
        actor.ipAddress(),
        ACTION_CANCEL,
        TARGET_TYPE,
        String.valueOf(v.getId()),
        "%s %s, hiệu lực dự kiến %s, bắt đồng ý lại: %s; chuyển về bản nháp %d"
            .formatted(
                type,
                v.label(),
                format(v.getEffectiveAt()),
                v.isRequireReconsent() ? "có" : "không",
                draft.getId()));
    return new CancelResult(v.label(), draft.getId());
  }

  private LegalDocumentDraft findDraft(LegalDocumentType type, long draftId) {
    return drafts
        .findByIdAndDocType(draftId, type)
        .orElseThrow(() -> new NotFoundException("Không có bản nháp " + draftId));
  }

  private String format(Instant instant) {
    return DATE_TIME.withZone(clock.getZone()).format(instant);
  }

  private static String strip(String value) {
    return value == null ? "" : value.strip();
  }

  private static VersionStatus statusOf(LegalDocumentVersion v, Instant now, Long activeId) {
    if (v.getEffectiveAt().isAfter(now)) {
      return VersionStatus.SCHEDULED;
    }
    return v.getId().equals(activeId) ? VersionStatus.ACTIVE : VersionStatus.EXPIRED;
  }

  private static VersionView toView(LegalDocumentVersion v, VersionStatus status) {
    return new VersionView(
        v.getId(),
        v.getDocType(),
        v.getVersionNo(),
        v.getVersionMinor(),
        v.label(),
        v.getEffectiveAt(),
        v.isRequireReconsent(),
        v.getChangeSummary(),
        v.getContent(),
        v.getContentFormat(),
        status,
        v.getPublishedAt());
  }

  private static DraftView toView(LegalDocumentDraft d) {
    return new DraftView(
        d.getId(),
        d.getDocType(),
        d.getContent(),
        d.getChangeSummary(),
        d.getEffectiveAt(),
        d.isRequireReconsent(),
        d.getUpdatedAt() != null ? d.getUpdatedAt() : d.getCreatedAt());
  }
}
