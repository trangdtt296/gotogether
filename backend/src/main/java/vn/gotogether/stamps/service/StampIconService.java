package vn.gotogether.stamps.service;

import java.util.List;
import java.util.Optional;
import java.util.UUID;
import java.util.stream.Collectors;
import java.util.stream.Stream;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.missions.api.StampIconApi;
import vn.gotogether.shared.audit.AdminAuditLogger;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.shared.error.NotFoundException;
import vn.gotogether.shared.storage.FileStorage;
import vn.gotogether.stamps.dto.request.StampIconForm;
import vn.gotogether.stamps.dto.response.AdminStampIcon;
import vn.gotogether.stamps.repository.StampIconRepository;
import vn.gotogether.stamps.repository.StampIconRepository.IconRecord;
import vn.gotogether.stamps.service.DesignAssetService.Actor;

/** ADM-20 tab Tem: danh sách hình tem. Mọi thay đổi ghi nhật ký quản trị (BR-08, ADM-25). */
@Service
@RequiredArgsConstructor
public class StampIconService implements StampIconApi {

  private static final String TARGET = "STAMP_ICON";

  private final StampIconRepository repository;
  private final DesignImageStore images;
  private final FileStorage storage;
  private final AdminAuditLogger audit;

  @Transactional(readOnly = true)
  public List<AdminStampIcon> icons() {
    return repository.icons().stream().map(this::toResponse).toList();
  }

  /** AC-02: hình mới ở trạng thái Tắt, admin xem trước rồi bật. */
  @Transactional
  public AdminStampIcon add(StampIconForm form, Actor actor) {
    DesignImageStore.checkStampIcon(form.image());
    String name = form.name().strip();
    String key = "u-" + UUID.randomUUID().toString().replace("-", "").substring(0, 20);
    long id =
        repository.add(key, name, images.save(form.image(), "stamp-icons"), actor.accountId());
    log(actor, "STAMP_ICON_CREATE", id, null, name);
    return get(id);
  }

  @Transactional
  public AdminStampIcon rename(long id, String newName, Actor actor) {
    IconRecord before = repository.lock(id).orElseThrow(StampIconService::notFound);
    if (before.builtIn()) {
      throw notFound();
    }
    String name = newName.strip();
    if (!name.equals(before.name())) {
      repository.rename(id, name, actor.accountId());
      log(actor, "STAMP_ICON_UPDATE", id, before.name(), name);
    }
    return get(id);
  }

  /** BR-07: tắt thì không chọn được nữa; nhiệm vụ và tem đang dùng vẫn giữ hình. */
  @Transactional
  public AdminStampIcon setEnabled(long id, boolean enabled, Actor actor) {
    IconRecord before = repository.lock(id).orElseThrow(StampIconService::notFound);
    if (before.enabled() != enabled) {
      repository.setEnabled(id, enabled, actor.accountId());
      log(actor, enabled ? "STAMP_ICON_ENABLE" : "STAMP_ICON_DISABLE", id, null, null);
    }
    return get(id);
  }

  /** BR-10: hình đang dùng ở nhiệm vụ hoặc huy hiệu thì chỉ tắt được. */
  @Transactional
  public void delete(long id, Actor actor) {
    IconRecord icon = repository.lock(id).orElseThrow(StampIconService::notFound);
    if (icon.builtIn()) {
      throw notFound();
    }
    if (!repository.deleteUnused(id)) {
      IconRecord used = repository.find(id).orElseThrow(StampIconService::notFound);
      throw new BusinessException(MsgCode.MSG_A20_06, HttpStatus.CONFLICT)
          .param("tên", used.name())
          .param("lý do", usage(used) + " đang dùng");
    }
    images.deleteAfterCommit(icon.fileKey());
    log(actor, "STAMP_ICON_DELETE", id, icon.name(), null);
  }

  private static String usage(IconRecord i) {
    return Stream.of(
            i.missionCount() > 0 ? i.missionCount() + " nhiệm vụ" : "",
            i.badgeCount() > 0 ? i.badgeCount() + " huy hiệu" : "")
        .filter(s -> !s.isEmpty())
        .collect(Collectors.joining(", "));
  }

  @Override
  @Transactional(readOnly = true)
  public List<StampIconOption> enabled() {
    return repository.icons().stream().filter(IconRecord::enabled).map(this::toOption).toList();
  }

  @Override
  @Transactional(readOnly = true)
  public Optional<StampIconOption> find(long id) {
    return repository.find(id).map(this::toOption);
  }

  private AdminStampIcon get(long id) {
    return repository.find(id).map(this::toResponse).orElseThrow(StampIconService::notFound);
  }

  private StampIconOption toOption(IconRecord i) {
    return new StampIconOption(i.id(), i.key(), i.name(), url(i), i.enabled());
  }

  private AdminStampIcon toResponse(IconRecord i) {
    return new AdminStampIcon(
        i.id(),
        i.key(),
        i.name(),
        i.builtIn(),
        url(i),
        i.enabled(),
        i.missionCount(),
        i.badgeCount(),
        i.createdAt());
  }

  private String url(IconRecord i) {
    return i.builtIn() ? null : storage.publicUrl(i.fileKey()).orElse(null);
  }

  private void log(Actor actor, String action, long id, String before, String after) {
    audit.logChange(
        actor.accountId(),
        actor.role(),
        actor.ipAddress(),
        action,
        TARGET,
        String.valueOf(id),
        before,
        after,
        null);
  }

  private static NotFoundException notFound() {
    return new NotFoundException("Không tìm thấy hình tem.");
  }
}
