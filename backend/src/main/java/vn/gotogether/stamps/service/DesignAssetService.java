package vn.gotogether.stamps.service;

import java.util.List;
import java.util.UUID;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.missions.api.StampIconApi;
import vn.gotogether.missions.api.StampIconApi.StampIconOption;
import vn.gotogether.shared.audit.AdminAuditLogger;
import vn.gotogether.shared.error.ApiException;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.ErrorCode;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.shared.error.NotFoundException;
import vn.gotogether.shared.storage.FileStorage;
import vn.gotogether.stamps.dto.request.CreateBadgeRequest;
import vn.gotogether.stamps.dto.request.PosterTemplateForm;
import vn.gotogether.stamps.dto.request.SaveBadgeRequest;
import vn.gotogether.stamps.dto.request.SavePosterTemplateRequest;
import vn.gotogether.stamps.dto.response.AdminBadge;
import vn.gotogether.stamps.dto.response.AdminPosterTemplate;
import vn.gotogether.stamps.repository.DesignAssetRepository;
import vn.gotogether.stamps.repository.DesignAssetRepository.BadgeRecord;
import vn.gotogether.stamps.repository.DesignAssetRepository.TemplateRecord;
import vn.gotogether.stamps.service.DesignImageStore.Frame;

/** ADM-20 Mẫu poster và huy hiệu. Mọi thay đổi ghi nhật ký quản trị (ADM-25). */
@Service
@RequiredArgsConstructor
public class DesignAssetService {

  private static final String TEMPLATE = "POSTER_TEMPLATE";

  private final DesignAssetRepository repository;
  private final DesignImageStore backgrounds;
  private final FileStorage storage;
  private final AdminAuditLogger audit;
  private final StampIconApi icons;

  public record Actor(String accountId, String role, String ipAddress) {}

  @Transactional(readOnly = true)
  public List<AdminPosterTemplate> templates() {
    return repository.templates().stream().map(this::toResponse).toList();
  }

  /** AC-01: mẫu mới ở trạng thái Tắt, admin xem trước rồi bật. */
  @Transactional
  public AdminPosterTemplate addTemplate(PosterTemplateForm form, Actor actor) {
    DesignImageStore.check(form.portrait(), Frame.PORTRAIT);
    DesignImageStore.check(form.square(), Frame.SQUARE);
    String name = form.name().strip();
    long id =
        repository.addTemplate(
            name,
            form.textTone(),
            backgrounds.save(form.portrait(), "poster-templates"),
            backgrounds.save(form.square(), "poster-templates"),
            actor.accountId());
    log(actor, "POSTER_TEMPLATE_CREATE", TEMPLATE, id, null, name);
    return template(id);
  }

  @Transactional
  public AdminPosterTemplate updateTemplate(long id, SavePosterTemplateRequest body, Actor actor) {
    TemplateRecord before = find(repository.lockTemplates(), id);
    if (before.builtIn()) {
      throw templateNotFound();
    }
    String name = body.name().strip();
    if (!name.equals(before.name()) || !body.textTone().equals(before.textTone())) {
      repository.updateTemplate(id, name, body.textTone(), actor.accountId());
      log(
          actor,
          "POSTER_TEMPLATE_UPDATE",
          TEMPLATE,
          id,
          describe(before.name(), before.textTone()),
          describe(name, body.textTone()));
    }
    return template(id);
  }

  /** BR-01, AT-01: không tắt được mẫu Cơ bản cuối cùng đang bật. */
  @Transactional
  public AdminPosterTemplate setTemplateEnabled(long id, boolean enabled, Actor actor) {
    List<TemplateRecord> all = repository.lockTemplates();
    TemplateRecord current = find(all, id);
    if (current.enabled() == enabled) {
      return toResponse(current);
    }
    if (!enabled && all.stream().filter(TemplateRecord::enabled).count() == 1) {
      throw new BusinessException(MsgCode.MSG_A20_02, HttpStatus.CONFLICT);
    }
    repository.setTemplateEnabled(id, enabled, actor.accountId());
    log(
        actor,
        enabled ? "POSTER_TEMPLATE_ENABLE" : "POSTER_TEMPLATE_DISABLE",
        TEMPLATE,
        id,
        null,
        null);
    return template(id);
  }

  /** BR-10: người đang chọn mẫu này về mẫu đầu tiên đang bật (APP-25 A3). */
  @Transactional
  public void deleteTemplate(long id, Actor actor) {
    List<TemplateRecord> all = repository.lockTemplates();
    TemplateRecord current = find(all, id);
    if (current.builtIn()) {
      throw templateNotFound();
    }
    if (current.enabled() && all.stream().filter(TemplateRecord::enabled).count() == 1) {
      throw new BusinessException(MsgCode.MSG_A20_02, HttpStatus.CONFLICT);
    }
    repository.deleteTemplate(id);
    backgrounds.deleteAfterCommit(current.portraitKey(), current.squareKey());
    log(actor, "POSTER_TEMPLATE_DELETE", TEMPLATE, id, current.name(), null);
  }

  @Transactional(readOnly = true)
  public List<AdminBadge> badges() {
    return repository.badges().stream().map(this::toResponse).toList();
  }

  /** BR-09: huy hiệu mới ở trạng thái Tắt, admin xem lại rồi bật. */
  @Transactional
  public AdminBadge addBadge(CreateBadgeRequest body, Actor actor) {
    requireSelectable(body.stampIconId());
    String code =
        DesignAssetRepository.CUSTOM_CODE
            + UUID.randomUUID().toString().replace("-", "").substring(0, 20);
    long id =
        repository.addBadge(
            code,
            body.name().strip(),
            body.description().strip(),
            body.ruleType(),
            body.threshold(),
            body.stampIconId(),
            actor.accountId());
    BadgeRecord created = repository.lockBadge(id).orElseThrow(DesignAssetService::badgeNotFound);
    log(actor, "BADGE_CREATE", "BADGE", id, null, describe(created));
    return toResponse(created);
  }

  /** BR-04: điều kiện mới áp dụng từ lúc lưu; huy hiệu đã trao giữ nguyên. */
  @Transactional
  public AdminBadge updateBadge(long id, SaveBadgeRequest body, Actor actor) {
    BadgeRecord before = repository.lockBadge(id).orElseThrow(DesignAssetService::badgeNotFound);
    String name = body.name().strip();
    String description = body.description().strip();
    Long iconId = body.stampIconId();
    if (iconId == null && !before.builtIn()) {
      throw iconError("Chọn hình huy hiệu.");
    }
    // Hình đang giữ mà đã tắt thì vẫn lưu được, như nhiệm vụ (ADM-04 BR-09)
    if (iconId != null && !iconId.equals(before.stampIconId())) {
      requireSelectable(iconId);
    }
    int threshold = thresholdEditable(before) ? body.threshold() : before.threshold();
    BadgeRecord after =
        new BadgeRecord(
            id,
            before.code(),
            name,
            description,
            before.ruleType(),
            threshold,
            body.enabled(),
            before.awardedCount(),
            iconId);
    if (!after.equals(before)) {
      repository.updateBadge(after, actor.accountId());
      log(actor, "BADGE_UPDATE", "BADGE", id, describe(before), describe(after));
    }
    return toResponse(after);
  }

  /** BR-04, BR-10: huy hiệu đã có người nhận thì chỉ tắt được. */
  @Transactional
  public void deleteBadge(long id, Actor actor) {
    BadgeRecord badge = repository.lockBadge(id).orElseThrow(DesignAssetService::badgeNotFound);
    if (badge.builtIn()) {
      throw badgeNotFound();
    }
    if (!repository.deleteUnawardedBadge(id)) {
      throw new BusinessException(MsgCode.MSG_A20_06, HttpStatus.CONFLICT)
          .param("tên", badge.name())
          .param("lý do", repository.awardedCount(id) + " người đã nhận");
    }
    log(actor, "BADGE_DELETE", "BADGE", id, describe(badge), null);
  }

  /** QĐ-74: "Đủ mùa" tính theo số tuần thật của mùa nên không có ngưỡng để sửa. */
  private static boolean thresholdEditable(BadgeRecord b) {
    return !"FULL_SEASON_WEEKS".equals(b.ruleType());
  }

  private AdminPosterTemplate template(long id) {
    return toResponse(find(repository.templates(), id));
  }

  private static TemplateRecord find(List<TemplateRecord> all, long id) {
    return all.stream()
        .filter(t -> t.id() == id)
        .findFirst()
        .orElseThrow(DesignAssetService::templateNotFound);
  }

  private AdminPosterTemplate toResponse(TemplateRecord t) {
    return new AdminPosterTemplate(
        t.id(),
        t.name(),
        t.builtIn(),
        t.textTone(),
        t.builtIn() ? null : storage.publicUrl(t.portraitKey()).orElse(null),
        t.builtIn() ? null : storage.publicUrl(t.squareKey()).orElse(null),
        t.enabled(),
        t.createdAt());
  }

  private void requireSelectable(long iconId) {
    if (icons.find(iconId).filter(StampIconOption::enabled).isEmpty()) {
      throw iconError("Hình này đã tắt, chọn hình khác.");
    }
  }

  private AdminBadge toResponse(BadgeRecord b) {
    return new AdminBadge(
        b.id(),
        b.code(),
        b.builtIn(),
        b.name(),
        b.description(),
        b.ruleType(),
        b.threshold(),
        thresholdEditable(b),
        b.enabled(),
        b.awardedCount(),
        b.stampIconId() == null ? null : icons.find(b.stampIconId()).orElse(null));
  }

  private static String describe(String name, String textTone) {
    return name + ", chữ " + ("LIGHT".equals(textTone) ? "sáng" : "tối");
  }

  private String describe(BadgeRecord b) {
    return b.name()
        + " · "
        + b.description()
        + (thresholdEditable(b) ? " · ngưỡng " + b.threshold() : "")
        + (b.stampIconId() == null
            ? ""
            : " · hình " + icons.find(b.stampIconId()).map(StampIconOption::name).orElse("?"))
        + (b.enabled() ? " · Bật" : " · Tắt");
  }

  private void log(
      Actor actor, String action, String targetType, long id, String before, String after) {
    audit.logChange(
        actor.accountId(),
        actor.role(),
        actor.ipAddress(),
        action,
        targetType,
        String.valueOf(id),
        before,
        after,
        null);
  }

  private static NotFoundException templateNotFound() {
    return new NotFoundException("Không tìm thấy mẫu poster.");
  }

  private static ApiException iconError(String message) {
    return new ApiException(ErrorCode.VALIDATION, message);
  }

  private static NotFoundException badgeNotFound() {
    return new NotFoundException("Không tìm thấy huy hiệu.");
  }
}
