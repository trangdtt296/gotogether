package vn.gotogether.users.service;

import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.settings.api.LegalDocumentAdminApi;
import vn.gotogether.settings.api.LegalDocumentAdminApi.Actor;
import vn.gotogether.settings.api.LegalDocumentAdminApi.NewVersion;
import vn.gotogether.settings.api.LegalDocumentAdminApi.VersionView;
import vn.gotogether.settings.api.LegalDocumentType;
import vn.gotogether.users.api.AccountStatus;
import vn.gotogether.users.dto.request.PublishLegalDocumentRequest;
import vn.gotogether.users.dto.response.LegalDocumentAdminResponse;
import vn.gotogether.users.dto.response.LegalDocumentVersionAdminResponse;
import vn.gotogether.users.repository.AppUserRepository;
import vn.gotogether.users.repository.UserConsentRepository;

/**
 * ADM-26: ghép phiên bản văn bản (module settings) với số người đã đồng ý (bảng {@code
 * user_consent} của module users). Đặt ở users vì users đã phụ thuộc settings, tránh phụ thuộc
 * vòng.
 */
@Service
@RequiredArgsConstructor
public class LegalDocumentAdminService {

  private final LegalDocumentAdminApi legalDocuments;
  private final UserConsentRepository consents;
  private final AppUserRepository users;

  @Transactional(readOnly = true)
  public LegalDocumentAdminResponse overview(LegalDocumentType type) {
    List<VersionView> versions = legalDocuments.versions(type);
    Map<Long, Long> counts =
        versions.isEmpty()
            ? Map.of()
            : consents.countByVersionIds(versions.stream().map(VersionView::id).toList()).stream()
                .collect(
                    Collectors.toMap(
                        UserConsentRepository.VersionConsentCount::getVersionId,
                        UserConsentRepository.VersionConsentCount::getTotal));
    VersionView latest = versions.isEmpty() ? null : versions.getFirst();
    Integer no = latest == null ? null : latest.versionNo();
    Integer minor = latest == null ? null : latest.versionMinor();
    return new LegalDocumentAdminResponse(
        type,
        versions.stream().map(v -> toResponse(v, counts.getOrDefault(v.id(), 0L))).toList(),
        label(LegalDocumentAdminApi.nextVersion(no, minor, true)),
        label(LegalDocumentAdminApi.nextVersion(no, minor, false)),
        latest == null ? null : latest.effectiveAt(),
        // MSG-A26-01 {n}: tài khoản đang hoạt động sẽ được hỏi khi mở app (BR-02)
        users.countByStatus(AccountStatus.ACTIVE));
  }

  /** AC-01: đăng phiên bản mới. */
  public LegalDocumentVersionAdminResponse publish(
      LegalDocumentType type, PublishLegalDocumentRequest body, Actor actor) {
    VersionView v =
        legalDocuments.publish(
            new NewVersion(
                type,
                body.content(),
                body.changeSummary(),
                body.effectiveAt(),
                Boolean.TRUE.equals(body.requireReconsent())),
            actor);
    return toResponse(v, 0);
  }

  /** Hủy lịch phiên bản mới nhất chưa tới giờ hiệu lực. */
  public void cancel(LegalDocumentType type, long versionId, Actor actor) {
    legalDocuments.cancel(type, versionId, actor);
  }

  private static String label(int[] version) {
    return version[0] + "." + version[1];
  }

  private static LegalDocumentVersionAdminResponse toResponse(VersionView v, long consentCount) {
    return new LegalDocumentVersionAdminResponse(
        v.id(),
        v.type(),
        v.versionLabel(),
        v.effectiveAt(),
        v.requireReconsent(),
        v.changeSummary(),
        v.content(),
        v.status(),
        consentCount,
        v.publishedAt());
  }
}
