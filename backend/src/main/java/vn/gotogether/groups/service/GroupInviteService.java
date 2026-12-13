package vn.gotogether.groups.service;

import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import vn.gotogether.groups.dto.response.GroupInviteResponse;
import vn.gotogether.groups.repository.MyGroupRepository;
import vn.gotogether.settings.api.ParamKey;
import vn.gotogether.settings.api.SystemParameterApi;
import vn.gotogether.shared.error.NotFoundException;
import vn.gotogether.shared.storage.FileStorage;

/** Mã và đường dẫn mời của nhóm (APP-13). */
@Service
@RequiredArgsConstructor
public class GroupInviteService {

  private final MyGroupRepository groups;
  private final SystemParameterApi parameters;
  private final FileStorage storage;

  @Value("${app.invite.base-url}")
  private String inviteBaseUrl;

  /** Mọi thành viên đều mời được; người ngoài nhóm không xem được mã mời. */
  @Transactional(readOnly = true)
  public GroupInviteResponse invite(long userId, long groupId) {
    var row =
        groups
            .findInvite(groupId, userId)
            .orElseThrow(() -> new NotFoundException("Không tìm thấy nhóm."));
    return new GroupInviteResponse(
        row.id(),
        row.name(),
        row.avatarKey() == null ? null : storage.publicUrl(row.avatarKey()).orElse(null),
        row.memberCount(),
        parameters.getInt(ParamKey.GROUP_MAX_MEMBERS),
        row.leader(),
        row.inviteCode(),
        inviteBaseUrl.replaceAll("/+$", "") + "/join/" + row.inviteCode()); // BR-05
  }
}
