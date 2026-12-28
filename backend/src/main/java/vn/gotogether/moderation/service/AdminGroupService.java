package vn.gotogether.moderation.service;

import java.time.Clock;
import java.time.Instant;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.cities.api.CityApi;
import vn.gotogether.groups.api.GroupModerationApi;
import vn.gotogether.groups.api.GroupModerationApi.Renamed;
import vn.gotogether.leaderboard.api.GroupProgressApi;
import vn.gotogether.leaderboard.api.GroupProgressApi.GroupProgress;
import vn.gotogether.moderation.dto.response.AdminGroupCity;
import vn.gotogether.moderation.dto.response.AdminGroupDetail;
import vn.gotogether.moderation.dto.response.AdminGroupRow;
import vn.gotogether.moderation.dto.response.GroupCompletionRow;
import vn.gotogether.moderation.repository.AdminGroupRepository;
import vn.gotogether.moderation.repository.AdminGroupRepository.GroupRecord;
import vn.gotogether.moderation.repository.ModerationItemRepository;
import vn.gotogether.moderation.service.ModerationReviewService.Actor;
import vn.gotogether.moderation.service.ModerationReviewService.Photo;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.shared.audit.AdminAuditLogger;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.shared.error.NotFoundException;
import vn.gotogether.shared.storage.FileStorage;
import vn.gotogether.shared.web.PageResponse;

/** ADM-17 Nhóm: tra cứu, đặt lại tên hoặc ẩn ảnh vi phạm. Không đụng tới thành viên (BR-03). */
@Service
@RequiredArgsConstructor
public class AdminGroupService {

  private static final String ACTIVE = "ACTIVE";

  private final AdminGroupRepository repository;
  private final GroupModerationApi groups;
  private final GroupProgressApi progress;
  private final CityApi cities;
  private final ModerationItemRepository actions;
  private final SystemParameterApi parameters;
  private final AdminAuditLogger audit;
  private final FileStorage storage;
  private final Clock clock;

  /** Luồng chính 1. */
  @Transactional(readOnly = true)
  public PageResponse<AdminGroupRow> search(String q, Long cityId, int page, int size) {
    String keyword = q == null ? "" : q.strip();
    return AdminUserHistoryService.toPage(
        page, size, (p, n) -> repository.search(keyword, cityId, p, n));
  }

  /** Vai trò Kiểm duyệt không có quyền ADM-18 nên bộ lọc có danh sách riêng. */
  @Transactional(readOnly = true)
  public List<AdminGroupCity> cities() {
    return cities.list().stream().map(c -> new AdminGroupCity(c.id(), c.name())).toList();
  }

  /** Luồng chính 2. Không chỉ đọc: yêu cầu vào nhóm quá hạn được dọn trước khi đếm. */
  @Transactional
  public AdminGroupDetail detail(long groupId) {
    GroupRecord g = find(groupId);
    boolean active = ACTIVE.equals(g.status());
    GroupProgress now = active ? progress.currentProgress(List.of(groupId)).get(groupId) : null;
    return new AdminGroupDetail(
        groupId,
        g.name(),
        g.inviteCode(),
        g.cityName(),
        g.avatarHidden() || g.avatarKey() == null
            ? null
            : storage.publicUrl(g.avatarKey()).orElse(null),
        g.avatarHidden(),
        g.createdAt(),
        g.status(),
        g.dissolvedAt(),
        parameters.getInt(ParamKey.GROUP_MAX_MEMBERS),
        active ? groups.pendingRequestCount(groupId) : 0,
        now == null ? 0 : now.seasonPoints(),
        now == null ? null : now.rank(),
        g.completionCount(),
        g.stampCount(),
        repository.members(groupId),
        repository.finalRanks(groupId));
  }

  @Transactional(readOnly = true)
  public PageResponse<GroupCompletionRow> completions(long groupId, int page, int size) {
    find(groupId);
    return AdminUserHistoryService.toPage(
        page, size, (p, n) -> repository.completions(groupId, p, n));
  }

  /** AC-02, BR-06: ảnh kép của một lượt thuộc nhóm; ảnh đã ẩn thì không trả. */
  @Transactional(readOnly = true)
  public Photo completionPhoto(long groupId, long completionId) {
    return ModerationReviewService.photo(
        storage, repository.completionPhotoKey(groupId, completionId));
  }

  /** AC-01, A1. */
  @Transactional
  public AdminGroupDetail rename(long groupId, String name, String reason, Actor actor) {
    String text = ActionReason.check(reason, MsgCode.MSG_A17_03);
    Renamed renamed = groups.rename(groupId, name);
    record("RENAME_GROUP", "GROUP_RENAME", groupId, renamed.before(), renamed.after(), text, actor);
    return detail(groupId);
  }

  /** AC-01, A1. */
  @Transactional
  public AdminGroupDetail hideAvatar(long groupId, String reason, Actor actor) {
    String text = ActionReason.check(reason, MsgCode.MSG_A17_03);
    groups.hideAvatar(groupId);
    record("HIDE_GROUP_AVATAR", "GROUP_AVATAR_HIDE", groupId, null, null, text, actor);
    return detail(groupId);
  }

  private void record(
      String action,
      String auditAction,
      long groupId,
      String before,
      String after,
      String reason,
      Actor actor) {
    actions.addAction(null, action, "GROUP", groupId, actor.adminId(), reason, Instant.now(clock));
    audit.logChange(
        actor.id(),
        actor.role(),
        actor.ipAddress(),
        auditAction,
        "PLAYER_GROUP",
        String.valueOf(groupId),
        before,
        after,
        reason);
  }

  private GroupRecord find(long groupId) {
    return repository.find(groupId).orElseThrow(() -> new NotFoundException("Nhóm không còn."));
  }
}
