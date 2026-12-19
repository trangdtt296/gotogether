package vn.gotogether.proposals.service;

import java.text.Normalizer;
import java.time.Clock;
import java.time.DayOfWeek;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
import java.time.temporal.TemporalAdjusters;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.cities.api.CityApi;
import vn.gotogether.cities.api.CityApi.CitySummary;
import vn.gotogether.proposals.dto.request.SaveProposalRequest;
import vn.gotogether.proposals.dto.response.ProposalFormResponse;
import vn.gotogether.proposals.dto.response.ProposalFormResponse.ProposalDraft;
import vn.gotogether.proposals.repository.ProposalRepository;
import vn.gotogether.proposals.repository.ProposalRepository.Content;
import vn.gotogether.proposals.repository.ProposalRepository.ProposalRow;
import vn.gotogether.settings.api.BannedWordApi;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.shared.error.NotFoundException;

/** APP-29 Gửi đề xuất nhiệm vụ. */
@Service
@RequiredArgsConstructor
public class ProposalSubmitService {

  static final int TITLE_MIN = 5;
  static final int TITLE_MAX = 60;
  static final int DESCRIPTION_MIN = 20;
  static final int DESCRIPTION_MAX = 300;
  private static final int ADDRESS_MAX = 255;
  private static final ZoneId VIETNAM = ZoneId.of("Asia/Ho_Chi_Minh");

  private final ProposalRepository repository;
  private final CityApi cities;
  private final BannedWordApi bannedWords;
  private final SystemParameterApi parameters;
  private final Clock clock;

  /**
   * @param proposalId đề xuất "Cần bổ sung" cần sửa (A1); {@code null} khi gửi mới
   */
  @Transactional(readOnly = true)
  public ProposalFormResponse form(long userId, Long proposalId) {
    int limit = parameters.getInt(ParamKey.COMMUNITY_PROPOSALS_PER_WEEK);
    if (proposalId == null) {
      return new ProposalFormResponse(limit, reachedLimit(userId, limit), null);
    }
    ProposalRow p = editable(userId, proposalId);
    return new ProposalFormResponse(
        limit,
        false,
        new ProposalDraft(
            p.id(),
            p.title(),
            p.description(),
            p.cityId(),
            "CITY_FREE".equals(p.locationType()),
            p.latitude(),
            p.longitude(),
            p.address(),
            p.difficulty(),
            p.showName(),
            p.reviewerNote()));
  }

  @Transactional
  public long submit(long userId, SaveProposalRequest request) {
    Content content = validate(request);
    repository.lockUser(userId);
    // BR-06, V-06
    if (reachedLimit(userId, parameters.getInt(ParamKey.COMMUNITY_PROPOSALS_PER_WEEK))) {
      throw new BusinessException(MsgCode.MSG_29_07, HttpStatus.CONFLICT);
    }
    checkDuplicate(userId, content, null);
    Instant now = Instant.now(clock);
    long id = repository.insert(userId, content, now);
    repository.addHistory(id, null, "SUBMITTED", userId, now);
    return id;
  }

  /** A1: chỉ đề xuất "Cần bổ sung" của chính mình; không tính thêm vào giới hạn tuần. */
  @Transactional
  public void resubmit(long userId, long proposalId, SaveProposalRequest request) {
    Content content = validate(request);
    repository.lockUser(userId);
    ProposalRow current = editable(userId, proposalId);
    checkDuplicate(userId, content, proposalId);
    Instant now = Instant.now(clock);
    repository.resubmit(proposalId, userId, content, now);
    repository.addHistory(proposalId, current.status(), "SUBMITTED", userId, now);
  }

  /** APP-44 A3 (BR-03): chỉ đề xuất "Đã gửi" của chính mình. */
  @Transactional
  public void withdraw(long userId, long proposalId) {
    repository.lockUser(userId);
    repository
        .find(userId, proposalId)
        .filter(p -> "SUBMITTED".equals(p.status()))
        .orElseThrow(() -> new NotFoundException("Đề xuất không còn ở trạng thái Đã gửi."));
    Instant now = Instant.now(clock);
    repository.withdraw(proposalId, userId, now);
    repository.addHistory(proposalId, "SUBMITTED", "WITHDRAWN", userId, now);
  }

  private ProposalRow editable(long userId, long proposalId) {
    return repository
        .find(userId, proposalId)
        .filter(p -> "NEEDS_INFO".equals(p.status()))
        .orElseThrow(() -> new NotFoundException("Đề xuất không còn chờ bổ sung."));
  }

  // V-07, BR-10
  private void checkDuplicate(long userId, Content c, Long excludeId) {
    if (repository.hasOpenDuplicate(userId, c.cityId(), c.title(), excludeId)) {
      throw new BusinessException(MsgCode.MSG_29_10, HttpStatus.CONFLICT);
    }
  }

  // BR-06: tuần Thứ Hai 00:00 tới Chủ nhật 23:59:59, giờ Việt Nam
  private boolean reachedLimit(long userId, int limit) {
    Instant weekStart =
        LocalDate.now(clock.withZone(VIETNAM))
            .with(TemporalAdjusters.previousOrSame(DayOfWeek.MONDAY))
            .atStartOfDay(VIETNAM)
            .toInstant();
    return repository.countSubmittedSince(userId, weekStart) >= limit;
  }

  private Content validate(SaveProposalRequest r) {
    String title = normalize(r.title()).replaceAll("\\s+", " ");
    String description = normalize(r.description());
    // V-01, V-02 (BR-01, BR-03)
    check("title", title, TITLE_MIN, TITLE_MAX, MsgCode.MSG_29_01);
    check("description", description, DESCRIPTION_MIN, DESCRIPTION_MAX, MsgCode.MSG_29_02);
    // V-04, BR-08
    CitySummary city =
        cities.find(r.cityId()).orElseThrow(() -> new BusinessException(MsgCode.MSG_29_09));
    if (r.free()) {
      return content(r, title, description, "CITY_FREE", null, null, null);
    }
    // V-03
    Double lat = r.latitude();
    Double lng = r.longitude();
    String address = normalize(r.address());
    if (lat == null || lng == null || address.isEmpty()) {
      throw new BusinessException(MsgCode.MSG_29_03);
    }
    // APP-30 V-01: kiểm tra lại ở máy chủ
    if (!cities.containsPoint(city.id(), lat, lng)) {
      throw new BusinessException(MsgCode.MSG_30_01).param("thành phố", city.name());
    }
    return content(
        r,
        title,
        description,
        "SINGLE_POINT",
        lat,
        lng,
        address.substring(0, Math.min(address.length(), ADDRESS_MAX)));
  }

  private static Content content(
      SaveProposalRequest r,
      String title,
      String description,
      String type,
      Double lat,
      Double lng,
      String address) {
    return new Content(
        r.cityId(), title, description, type, lat, lng, address, r.difficulty(), r.showName());
  }

  private void check(String field, String text, int min, int max, MsgCode lengthCode) {
    int length = text.codePointCount(0, text.length());
    if (length < min || length > max) {
      throw new BusinessException(lengthCode);
    }
    // BR-03: app đọc "field" để báo dưới đúng ô
    if (bannedWords.containsBannedWord(text)) {
      throw new BusinessException(MsgCode.MSG_29_11).param("field", field);
    }
  }

  private static String normalize(String raw) {
    return raw == null ? "" : Normalizer.normalize(raw.strip(), Normalizer.Form.NFC);
  }
}
