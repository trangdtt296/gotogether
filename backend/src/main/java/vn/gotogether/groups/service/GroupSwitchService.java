package vn.gotogether.groups.service;

import java.time.Instant;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import vn.gotogether.groups.repository.GroupWriteRepository;
import vn.gotogether.groups.repository.GroupWriteRepository.Membership;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.shared.error.ApiException;
import vn.gotogether.shared.error.ErrorCode;
import vn.gotogether.shared.time.GameWeekService;

/** Đổi nhóm trong cùng thành phố, dùng chung cho tạo nhóm (APP-12) và xin vào nhóm (APP-14). */
@Service
@RequiredArgsConstructor
class GroupSwitchService {

  private final GroupWriteRepository groups;
  private final SystemParameterApi parameters;
  private final GameWeekService gameWeeks;

  /** APP-14 BR-10, QĐ-52: nhóm mới ở thành phố đã từng có nhóm tính là 1 lần đổi trong tuần. */
  void checkLimit(long userId, long cityId, Instant now) {
    if (!groups.hasJoinedCity(userId, cityId)) {
      return;
    }
    Instant weekStart =
        groups
            .currentSeasonWeekStart(now)
            .orElseGet(() -> gameWeeks.weekOf(now).start().toInstant());
    if (groups.countSwitches(userId, cityId, weekStart)
        >= parameters.getInt(ParamKey.GROUP_SWITCH_PER_WEEK)) {
      // SRS ghi MSG-14-11 nhưng mã này đang trùng với "Nhóm đã đủ người" (docs/ba-notes.md)
      throw new ApiException(
          ErrorCode.CONFLICT, "Mỗi tuần bạn chỉ được đổi nhóm 1 lần ở mỗi thành phố.");
    }
  }

  /** Rời nhóm cũ; người cuối cùng rời thì nhóm giải tán (APP-14 BR-09). */
  void leave(long userId, Membership current, Instant now) {
    groups.lockGroup(current.groupId());
    // TODO(KAN-51): trưởng nhóm chọn người kế nhiệm ở APP-16 (BR-07 của APP-16) rồi mới rời
    if (current.leader() && current.memberCount() > 1) {
      throw new ApiException(
          ErrorCode.CONFLICT,
          "Bạn đang là trưởng nhóm " + current.groupName() + ". Cần chuyển quyền trước khi rời.");
    }
    groups.leave(current.groupId(), userId, now);
    if (current.memberCount() <= 1) {
      groups.dissolve(current.groupId(), now);
    }
  }
}
