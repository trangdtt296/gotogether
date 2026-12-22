package vn.gotogether.groups.service;

import java.time.Clock;
import java.time.Instant;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.groups.domain.GroupNamePolicy;
import vn.gotogether.groups.dto.response.GroupManageResponse;
import vn.gotogether.groups.repository.GroupManageRepository;
import vn.gotogether.groups.repository.GroupManageRepository.Member;
import vn.gotogether.groups.repository.GroupManageRepository.RequestRow;
import vn.gotogether.groups.repository.GroupWriteRepository;
import vn.gotogether.groups.repository.MyGroupRepository;
import vn.gotogether.settings.api.BannedWordApi;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.shared.analytics.ServerEvents;
import vn.gotogether.shared.error.ApiException;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.ErrorCode;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.shared.storage.FileStorage;

/**
 * Quản lý nhóm (APP-16). Mọi thao tác khóa dòng nhóm trước rồi mới đọc vai trò, số thành viên. V-01
 * kiểm tra ở máy chủ. Thông báo cho người liên quan: {@link GroupNotifier}.
 */
@Service
@RequiredArgsConstructor
public class GroupManageService {

  private final GroupNotifier notifier;
  private final GroupManageRepository repository;
  private final GroupWriteRepository groups;
  private final MyGroupRepository myGroups;
  private final JoinRequestExpiry expiry;
  private final SystemParameterApi parameters;
  private final BannedWordApi bannedWords;
  private final FileStorage storage;
  private final Clock clock;

  @Transactional
  public GroupManageResponse view(long userId, long groupId) {
    Member me = member(userId, groupId);
    expiry.expire(Instant.now(clock));
    var group =
        myGroups.findActive(userId).stream()
            .filter(g -> g.id() == groupId)
            .findFirst()
            .orElseThrow(GroupManageService::notMember);
    List<GroupManageResponse.ManagedMember> members =
        myGroups.findMembers(groupId).stream()
            .map(
                m ->
                    new GroupManageResponse.ManagedMember(
                        m.userId(),
                        m.name(),
                        viewUrl(m.avatar()),
                        m.leader(),
                        m.userId() == userId))
            .toList();
    // BR-01: chỉ trưởng nhóm thấy yêu cầu chờ duyệt
    List<GroupManageResponse.JoinRequest> requests =
        me.leader()
            ? repository.findPendingRequests(groupId).stream()
                .map(
                    r ->
                        new GroupManageResponse.JoinRequest(
                            r.id(),
                            r.name(),
                            viewUrl(r.avatar()),
                            r.requestedAt(),
                            r.wasRemovedBefore()))
                .toList()
            : List.of();
    return new GroupManageResponse(
        groupId,
        group.name(),
        viewUrl(group.avatarKey()),
        parameters.getInt(ParamKey.GROUP_MAX_MEMBERS),
        me.leader(),
        members,
        requests);
  }

  /** A2, V-02: kiểm tra tên như APP-12. */
  @Transactional
  public void rename(long userId, long groupId, String rawName) {
    asLeader(userId, groupId);
    String name = GroupNamePolicy.normalize(rawName);
    MsgCode error = GroupNamePolicy.check(name);
    if (error != null) {
      throw new BusinessException(error);
    }
    if (bannedWords.containsBannedWord(name)) {
      throw new BusinessException(MsgCode.MSG_12_03);
    }
    repository.rename(groupId, name, Instant.now(clock));
  }

  /** A1. */
  @Transactional
  public void changeAvatar(long userId, long groupId, String avatarKey) {
    asLeader(userId, groupId);
    if (avatarKey == null || !CreateGroupService.AVATAR_KEY.matcher(avatarKey).matches()) {
      throw new ApiException(ErrorCode.VALIDATION, "Ảnh nhóm không hợp lệ.");
    }
    repository.changeAvatar(groupId, avatarKey, Instant.now(clock));
  }

  /** A3. */
  @Transactional
  public void transferLeader(long userId, long groupId, Long targetId) {
    asLeader(userId, groupId);
    Member target = otherMember(userId, groupId, targetId);
    repository.transferLeader(groupId, userId, target.userId(), Instant.now(clock));
    notifier.becameLeader(groupId, target.userId());
  }

  /** A4, BR-03. */
  @Transactional
  public void removeMember(long userId, long groupId, long targetId) {
    asLeader(userId, groupId);
    Member target = otherMember(userId, groupId, targetId);
    repository.remove(groupId, target.userId(), Instant.now(clock));
    notifier.removed(groupId, target.userId());
  }

  /** A5, BR-04. */
  @Transactional
  public void dissolve(long userId, long groupId) {
    asLeader(userId, groupId);
    notifier.dissolving(groupId, userId);
    groups.dissolve(groupId, Instant.now(clock));
  }

  /** A6, BR-07: trưởng nhóm còn người khác phải chọn người kế nhiệm; người cuối thì giải tán. */
  @Transactional
  public void leave(long userId, long groupId, Long successorId) {
    groups.lockGroup(groupId);
    Member me = member(userId, groupId);
    Instant now = Instant.now(clock);
    boolean last = myGroups.findMembers(groupId).size() <= 1;
    if (me.leader() && !last) {
      if (successorId == null) {
        throw new ApiException(ErrorCode.VALIDATION, "Bạn chọn trưởng nhóm mới trước khi rời.");
      }
      Member successor = otherMember(userId, groupId, successorId);
      repository.transferLeader(groupId, userId, successor.userId(), now);
      notifier.becameLeader(groupId, successor.userId());
    }
    groups.leave(groupId, userId, now);
    if (last) {
      groups.dissolve(groupId, now);
    } else {
      notifier.left(groupId, userId);
    }
  }

  /** A7: duyệt thì người gửi vào nhóm ngay. */
  @Transactional
  public void approve(long userId, long groupId, long requestId) {
    asLeader(userId, groupId);
    Instant now = Instant.now(clock);
    RequestRow request = pendingRequest(groupId, requestId, now);
    int max = parameters.getInt(ParamKey.GROUP_MAX_MEMBERS);
    if (myGroups.findMembers(groupId).size() >= max) {
      // BR-10: yêu cầu nằm chờ tới khi có chỗ
      throw new BusinessException(MsgCode.MSG_16_11, HttpStatus.CONFLICT).param("số", max);
    }
    boolean elsewhere =
        groups.activeMemberships(request.userId()).stream()
            .anyMatch(m -> m.cityId() == request.cityId());
    if (elsewhere) {
      throw new BusinessException(MsgCode.MSG_16_14, HttpStatus.CONFLICT);
    }
    repository.insertMember(groupId, request.userId(), request.cityId(), now);
    repository.decide(requestId, "APPROVED", userId, now);
    notifier.approved(groupId, request.userId(), userId);
    // APP-14 mục 12: số thành viên sau khi vào
    ServerEvents.record("group_join", "memberCount", myGroups.findMembers(groupId).size());
  }

  @Transactional
  public void reject(long userId, long groupId, long requestId) {
    asLeader(userId, groupId);
    Instant now = Instant.now(clock);
    RequestRow request = pendingRequest(groupId, requestId, now);
    repository.decide(requestId, "REJECTED", userId, now);
    notifier.declined(request.userId(), repository.groupName(groupId));
  }

  private RequestRow pendingRequest(long groupId, long requestId, Instant now) {
    expiry.expire(now);
    // Đã bị hủy, hết hạn hoặc xử lý ở máy khác: báo đã cập nhật để app tải lại
    return repository.findPendingRequests(groupId).stream()
        .filter(r -> r.id() == requestId)
        .findFirst()
        .orElseThrow(() -> new BusinessException(MsgCode.MSG_16_14, HttpStatus.CONFLICT));
  }

  private Member member(long userId, long groupId) {
    return repository.findMember(groupId, userId).orElseThrow(GroupManageService::notMember);
  }

  /** V-01. */
  private void asLeader(long userId, long groupId) {
    groups.lockGroup(groupId);
    if (!member(userId, groupId).leader()) {
      throw new BusinessException(MsgCode.MSG_16_10, HttpStatus.FORBIDDEN);
    }
  }

  /** V-03: người được thao tác phải còn trong nhóm và không phải chính mình. */
  private Member otherMember(long userId, long groupId, Long targetId) {
    if (targetId == null || targetId == userId) {
      throw new ApiException(ErrorCode.VALIDATION, "Bạn chọn một thành viên khác.");
    }
    return repository
        .findMember(groupId, targetId)
        .orElseThrow(() -> new BusinessException(MsgCode.MSG_16_08, HttpStatus.CONFLICT));
  }

  private static BusinessException notMember() {
    return new BusinessException(MsgCode.MSG_15_01, HttpStatus.NOT_FOUND);
  }

  private String viewUrl(String avatar) {
    return AvatarUrls.view(storage, avatar);
  }
}
