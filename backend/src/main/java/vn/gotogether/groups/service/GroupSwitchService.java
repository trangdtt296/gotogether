package vn.gotogether.groups.service;

import java.time.Instant;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import vn.gotogether.groups.repository.GroupManageRepository;
import vn.gotogether.groups.repository.GroupWriteRepository;
import vn.gotogether.groups.repository.GroupWriteRepository.Membership;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.shared.error.ApiException;
import vn.gotogether.shared.error.BusinessException;
import vn.gotogether.shared.error.ErrorCode;
import vn.gotogether.shared.error.MsgCode;
import vn.gotogether.shared.time.GameWeekService;

/** Đổi nhóm trong cùng thành phố, dùng chung cho tạo nhóm (APP-12) và xin vào nhóm (APP-14). */
@Service
@RequiredArgsConstructor
class GroupSwitchService {

  private final GroupWriteRepository groups;
  private final GroupManageRepository management;
  private final SystemParameterApi parameters;
  private final GameWeekService gameWeeks;
  private final GroupNotifier notifier;

  /** APP-14 BR-10, QĐ-52: nhóm mới ở thành phố đã từng có nhóm tính là 1 lần đổi trong tuần. */
  void checkLimit(long userId, long cityId, Instant now) {
    if (!groups.hasJoinedCity(userId, cityId)) {
      return;
    }
    Instant weekStart =
        groups
            .currentSeasonWeekStart(cityId, now)
            .orElseGet(() -> gameWeeks.weekOf(now).start().toInstant());
    int limit = parameters.getInt(ParamKey.GROUP_SWITCH_PER_WEEK);
    if (groups.countSwitches(userId, cityId, weekStart) >= limit) {
      throw new BusinessException(MsgCode.MSG_14_12, HttpStatus.CONFLICT).param("số lần", limit);
    }
  }

  /**
   * Rời nhóm cũ; người cuối cùng rời thì nhóm giải tán (APP-14 BR-09). Trưởng nhóm còn người khác
   * thì chuyển quyền cho {@code successorId} trong cùng giao dịch (APP-14 A4, APP-16 BR-07).
   */
  void leave(long userId, Membership current, Long successorId, Instant now) {
    groups.lockGroup(current.groupId());
    if (current.leader() && current.memberCount() > 1) {
      handOver(userId, current, successorId, now);
    }
    groups.leave(current.groupId(), userId, now);
    if (current.memberCount() <= 1) {
      groups.dissolve(current.groupId(), now);
    } else {
      notifier.left(current.groupId(), userId);
    }
  }

  private void handOver(long userId, Membership current, Long successorId, Instant now) {
    if (successorId == null || successorId == userId) {
      throw new ApiException(
          ErrorCode.CONFLICT,
          "Bạn đang là trưởng nhóm "
              + current.groupName()
              + ". Hãy chọn trưởng nhóm mới trước khi rời.");
    }
    if (management.findMember(current.groupId(), successorId).isEmpty()) {
      throw new BusinessException(MsgCode.MSG_16_08, HttpStatus.CONFLICT);
    }
    management.transferLeader(current.groupId(), userId, successorId, now);
    notifier.becameLeader(current.groupId(), successorId);
  }
}
