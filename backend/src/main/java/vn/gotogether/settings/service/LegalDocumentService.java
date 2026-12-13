package vn.gotogether.settings.service;

import java.time.Clock;
import java.time.Instant;
import java.util.Arrays;
import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.settings.api.LegalDocumentApi;
import vn.gotogether.settings.api.LegalDocumentType;
import vn.gotogether.settings.api.ReservedUsernameApi;
import vn.gotogether.settings.domain.LegalDocumentVersion;
import vn.gotogether.settings.domain.WordListEntry;
import vn.gotogether.settings.repository.LegalDocumentVersionRepository;
import vn.gotogether.settings.repository.WordListEntryRepository;

/** Cài đặt {@link LegalDocumentApi} và {@link ReservedUsernameApi}. */
@Service
@RequiredArgsConstructor
class LegalDocumentService implements LegalDocumentApi, ReservedUsernameApi {

  private final LegalDocumentVersionRepository versions;
  private final WordListEntryRepository words;
  private final Clock clock;

  @Override
  @Transactional(readOnly = true)
  public List<LegalDocumentRef> currentVersions() {
    Instant now = Instant.now(clock);
    return Arrays.stream(LegalDocumentType.values())
        .map(
            type ->
                versions
                    .findFirstByDocTypeAndEffectiveAtLessThanEqualOrderByVersionNoDescVersionMinorDesc(
                        type, now)
                    .map(LegalDocumentService::toRef)
                    .orElseThrow(
                        () -> new IllegalStateException("Chưa đăng phiên bản văn bản " + type)))
        .toList();
  }

  @Override
  @Transactional(readOnly = true)
  public List<ReconsentRequirement> reconsentRequirements() {
    Instant now = Instant.now(clock);
    return currentVersions().stream()
        .flatMap(
            current ->
                versions
                    .findFirstByDocTypeAndRequireReconsentTrueAndEffectiveAtLessThanEqualOrderByVersionNoDescVersionMinorDesc(
                        current.type(), now)
                    .map(
                        v ->
                            new ReconsentRequirement(
                                current,
                                versions
                                    .findByDocTypeAndVersionNoGreaterThanEqual(
                                        current.type(), v.getVersionNo())
                                    .stream()
                                    .map(LegalDocumentVersion::getId)
                                    .collect(Collectors.toSet())))
                    .stream())
        .toList();
  }

  @Override
  @Transactional(readOnly = true)
  public Optional<LegalDocumentContent> currentContent(LegalDocumentType type) {
    return versions
        .findFirstByDocTypeAndEffectiveAtLessThanEqualOrderByVersionNoDescVersionMinorDesc(
            type, Instant.now(clock))
        .map(
            v ->
                new LegalDocumentContent(
                    v.getId(),
                    v.getDocType(),
                    v.getVersionNo(),
                    v.label(),
                    v.getEffectiveAt(),
                    v.getContent(),
                    v.getContentFormat()));
  }

  @Override
  @Transactional(readOnly = true)
  public boolean isReserved(String username) {
    return words.existsByListTypeAndWord(WordListEntry.RESERVED_USERNAME, username);
  }

  private static LegalDocumentRef toRef(LegalDocumentVersion v) {
    return new LegalDocumentRef(
        v.getId(), v.getDocType(), v.getVersionNo(), v.getEffectiveAt(), v.getChangeSummary());
  }
}
