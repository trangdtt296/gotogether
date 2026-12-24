package vn.gotogether.groups.service;

import java.time.Clock;
import java.time.Instant;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.groups.api.GroupModerationApi;
import vn.gotogether.groups.domain.GroupNamePolicy;
import vn.gotogether.groups.repository.GroupManageRepository;
import vn.gotogether.groups.repository.GroupManageRepository.ModeratedGroup;
import vn.gotogether.groups.repository.GroupWriteRepository;
import vn.gotogether.settings.api.BannedWordApi;
import vn.gotogether.shared.error.ApiException;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.ErrorCode;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.shared.error.NotFoundException;

/** Cài đặt {@link GroupModerationApi} (KAN-52). */
@Service
@RequiredArgsConstructor
@Transactional(propagation = Propagation.MANDATORY)
class GroupModerationService implements GroupModerationApi {

  private final GroupManageRepository repository;
  private final GroupWriteRepository groups;
  private final JoinRequestExpiry expiry;
  private final BannedWordApi bannedWords;
  private final GroupNotifier notifier;
  private final Clock clock;

  @Override
  public Renamed rename(long groupId, String newName) {
    ModeratedGroup group = active(groupId);
    String name = GroupNamePolicy.normalize(newName);
    // ADM-17 V-01
    if (GroupNamePolicy.check(name) != null || bannedWords.containsBannedWord(name)) {
      throw new BusinessException(MsgCode.MSG_A17_02);
    }
    if (name.equals(group.name())) {
      throw new ApiException(ErrorCode.CONFLICT, "Tên mới trùng với tên hiện tại.");
    }
    repository.rename(groupId, name, Instant.now(clock));
    notifier.renamedByAdmin(groupId, group.name(), name);
    return new Renamed(group.name(), name);
  }

  @Override
  public void hideAvatar(long groupId) {
    if (!active(groupId).avatarVisible()) {
      throw new ApiException(ErrorCode.CONFLICT, "Nhóm đang dùng ảnh mặc định.");
    }
    repository.hideAvatar(groupId, Instant.now(clock));
    notifier.avatarHiddenByAdmin(groupId);
  }

  @Override
  public int pendingRequestCount(long groupId) {
    expiry.expire(Instant.now(clock));
    return repository.findPendingRequests(groupId).size();
  }

  /** ADM-17 BR-02: nhóm đã giải tán chỉ xem. */
  private ModeratedGroup active(long groupId) {
    groups.lockGroup(groupId);
    ModeratedGroup group =
        repository
            .findForModeration(groupId)
            .orElseThrow(() -> new NotFoundException("Nhóm không còn."));
    if (!group.active()) {
      throw new ApiException(ErrorCode.CONFLICT, "Nhóm đã giải tán, chỉ xem được.");
    }
    return group;
  }
}
