package vn.gotogether.groups.service;

import java.time.Clock;
import java.time.Instant;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.groups.api.GroupAccountApi;
import vn.gotogether.groups.repository.GroupManageRepository;
import vn.gotogether.groups.repository.GroupWriteRepository;
import vn.gotogether.groups.repository.GroupWriteRepository.Membership;
import vn.gotogether.groups.repository.JoinGroupRepository;

/** Cài đặt {@link GroupAccountApi} (KAN-21). */
@Service
@RequiredArgsConstructor
@Transactional(propagation = Propagation.MANDATORY)
class AccountGroupService implements GroupAccountApi {

  private final GroupWriteRepository groups;
  private final GroupManageRepository manage;
  private final JoinGroupRepository joins;
  private final GroupNotifier notifier;
  private final Clock clock;

  @Override
  public List<AccountGroup> groupsOf(long userId) {
    return groups.activeMemberships(userId).stream()
        .map(m -> new AccountGroup(m.groupName(), m.leader()))
        .toList();
  }

  @Override
  public void handOverLeadership(long userId) {
    Instant now = Instant.now(clock);
    for (Membership m : groups.activeMemberships(userId)) {
      if (m.leader()) {
        groups.lockGroup(m.groupId());
        handOver(m.groupId(), userId, now);
      }
    }
  }

  @Override
  public void takeOverFromLockedLeader(long userId) {
    Instant now = Instant.now(clock);
    for (Membership m : groups.activeMemberships(userId)) {
      groups.lockGroup(m.groupId());
      manage
          .lockedLeader(m.groupId())
          .filter(leader -> leader != userId)
          .ifPresent(
              leader -> {
                manage.transferLeader(m.groupId(), leader, userId, now);
                notifier.becameLeader(m.groupId(), userId);
              });
    }
  }

  @Override
  public void removeDeletedAccount(long userId) {
    Instant now = Instant.now(clock);
    for (Membership m : groups.activeMemberships(userId)) {
      long groupId = m.groupId();
      groups.lockGroup(groupId);
      if (m.memberCount() <= 1) {
        // Người cuối cùng: nhóm giải tán (APP-42 BR-07)
        groups.leaveDeletedAccount(groupId, userId, now);
        groups.dissolve(groupId, now);
        continue;
      }
      if (m.leader()) {
        handOver(groupId, userId, now);
      }
      // Không gửi "đã rời nhóm": tên người dùng đã xóa không còn để hiện
      groups.leaveDeletedAccount(groupId, userId, now);
    }
    joins.forgetUser(userId, now);
  }

  /** APP-16 BR-08: chuyển cho người vào nhóm sớm nhất, kèm yêu cầu chờ duyệt (BR-07). */
  private void handOver(long groupId, long userId, Instant now) {
    manage
        .earliestOtherMember(groupId, userId)
        .ifPresent(
            successor -> {
              manage.transferLeader(groupId, userId, successor, now);
              notifier.becameLeader(groupId, successor);
            });
  }
}
