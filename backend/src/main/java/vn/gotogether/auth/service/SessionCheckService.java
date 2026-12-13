package vn.gotogether.auth.service;

import java.time.Clock;
import java.time.Instant;
import java.util.Comparator;
import java.util.HashSet;
import java.util.List;
import java.util.Objects;
import java.util.Set;
import java.util.stream.Collectors;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.auth.dto.response.ConsentDocumentResponse;
import vn.gotogether.auth.dto.response.SessionStatusResponse;
import vn.gotogether.settings.api.LegalDocumentApi;
import vn.gotogether.settings.api.LegalDocumentApi.LegalDocumentRef;
import vn.gotogether.settings.api.LegalDocumentApi.ReconsentRequirement;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.users.api.UserAccountApi;
import vn.gotogether.users.api.UserAccountApi.UserProfile;

/** Kiểm tra phiên khi vào app và đồng ý lại điều khoản (APP-07 A7, A8, BR-14). */
@Service
@RequiredArgsConstructor
public class SessionCheckService {

  private final UserAccountApi users;
  private final LegalDocumentApi legalDocuments;
  private final Clock clock;

  @Transactional(readOnly = true)
  public SessionStatusResponse status(long userId) {
    UserProfile profile =
        users
            .findProfile(userId)
            .orElseThrow(() -> new BusinessException(MsgCode.MSG_01_04, HttpStatus.UNAUTHORIZED));
    Set<Long> consented = users.consentedDocumentIds(userId);
    List<LegalDocumentRef> missing =
        legalDocuments.reconsentRequirements().stream()
            .filter(r -> r.acceptedIds().stream().noneMatch(consented::contains))
            .map(ReconsentRequirement::current)
            .toList();
    return new SessionStatusResponse(
        profile.status(),
        profile.profileCompleted(),
        !missing.isEmpty(),
        missing.isEmpty() ? null : consentUpdate(missing));
  }

  /** Chỉ nhận đúng các phiên bản đang hiệu lực (BR-10 của APP-03). */
  @Transactional
  public void reconsent(long userId, List<Long> documentIds, String ipAddress) {
    List<Long> current =
        legalDocuments.currentVersions().stream().map(LegalDocumentRef::id).toList();
    if (!new HashSet<>(documentIds).containsAll(current)) {
      throw new BusinessException(MsgCode.MSG_03_13, HttpStatus.CONFLICT);
    }
    users.recordReconsent(userId, current, Instant.now(clock), ipAddress);
  }

  private SessionStatusResponse.ConsentUpdate consentUpdate(List<LegalDocumentRef> missing) {
    // Bảng đồng ý hiện đủ 2 ô tích nên trả cả các văn bản đang hiệu lực
    List<ConsentDocumentResponse> documents =
        legalDocuments.currentVersions().stream()
            .map(d -> new ConsentDocumentResponse(d.id(), d.type(), d.versionNo(), d.effectiveAt()))
            .toList();
    Instant updatedAt =
        missing.stream()
            .map(LegalDocumentRef::effectiveAt)
            .max(Comparator.naturalOrder())
            .orElseThrow();
    String summary =
        missing.stream()
            .map(LegalDocumentRef::changeSummary)
            .filter(Objects::nonNull)
            .collect(Collectors.joining(" "));
    return new SessionStatusResponse.ConsentUpdate(documents, updatedAt, summary);
  }
}
