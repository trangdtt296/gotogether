package vn.gotogether.groups.service;

import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.groups.dto.response.LeadershipHandoverResponse;
import vn.gotogether.groups.repository.GroupManageRepository;
import vn.gotogether.groups.repository.GroupWriteRepository;
import vn.gotogether.groups.repository.GroupWriteRepository.Membership;

/** Xem trước ai nhận quyền trưởng nhóm nếu người dùng xóa tài khoản (APP-42 BR-07, AT-18). */
@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class LeadershipHandoverService {

  private final GroupWriteRepository groups;
  private final GroupManageRepository manage;

  public List<LeadershipHandoverResponse> preview(long userId) {
    return groups.activeMemberships(userId).stream()
        .filter(Membership::leader)
        .map(
            m ->
                new LeadershipHandoverResponse(
                    m.groupName(),
                    // Cùng cách chọn người với lúc chuyển quyền thật (AccountGroupService)
                    manage
                        .earliestOtherMember(m.groupId(), userId)
                        .map(manage::displayName)
                        .orElse(null)))
        .toList();
  }
}
