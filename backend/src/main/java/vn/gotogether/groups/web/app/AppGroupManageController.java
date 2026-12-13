package vn.gotogether.groups.web.app;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.groups.dto.request.GroupAvatarRequest;
import vn.gotogether.groups.dto.request.RenameGroupRequest;
import vn.gotogether.groups.dto.request.SuccessorRequest;
import vn.gotogether.groups.dto.response.GroupManageResponse;
import vn.gotogether.groups.service.GroupManageService;
import vn.gotogether.shared.security.AuthenticatedAccess;
import vn.gotogether.shared.security.CurrentPrincipal;
import vn.gotogether.shared.web.ApiPaths;

/** Quản lý nhóm (APP-16). */
@Tag(name = "App – Nhóm")
@RestController
@RequiredArgsConstructor
@AuthenticatedAccess
public class AppGroupManageController {

  private static final String GROUP = ApiPaths.APP + "/groups/{groupId}";

  private final GroupManageService manage;

  @Operation(summary = "Thông tin, thành viên và yêu cầu chờ duyệt (APP-16)")
  @GetMapping(GROUP + "/manage")
  public GroupManageResponse view(@PathVariable long groupId) {
    return manage.view(CurrentPrincipal.accountId(), groupId);
  }

  @Operation(summary = "Đổi tên nhóm, chỉ trưởng nhóm (APP-16 AC-02)")
  @PutMapping(GROUP + "/name")
  @ResponseStatus(HttpStatus.NO_CONTENT)
  public void rename(@PathVariable long groupId, @RequestBody RenameGroupRequest body) {
    manage.rename(CurrentPrincipal.accountId(), groupId, body.name());
  }

  @Operation(summary = "Đổi ảnh nhóm, chỉ trưởng nhóm (APP-16 AC-01)")
  @PutMapping(GROUP + "/avatar")
  @ResponseStatus(HttpStatus.NO_CONTENT)
  public void changeAvatar(@PathVariable long groupId, @RequestBody GroupAvatarRequest body) {
    manage.changeAvatar(CurrentPrincipal.accountId(), groupId, body.avatarKey());
  }

  @Operation(summary = "Chuyển quyền trưởng nhóm (APP-16 A3)")
  @PutMapping(GROUP + "/leader")
  @ResponseStatus(HttpStatus.NO_CONTENT)
  public void transferLeader(@PathVariable long groupId, @RequestBody SuccessorRequest body) {
    manage.transferLeader(CurrentPrincipal.accountId(), groupId, body.userId());
  }

  @Operation(summary = "Xóa thành viên, chỉ trưởng nhóm (APP-16 A4)")
  @DeleteMapping(GROUP + "/members/{userId}")
  @ResponseStatus(HttpStatus.NO_CONTENT)
  public void removeMember(@PathVariable long groupId, @PathVariable long userId) {
    manage.removeMember(CurrentPrincipal.accountId(), groupId, userId);
  }

  @Operation(summary = "Rời nhóm; trưởng nhóm kèm người kế nhiệm (APP-16 AC-04, AC-09)")
  @PostMapping(GROUP + "/leave")
  @ResponseStatus(HttpStatus.NO_CONTENT)
  public void leave(@PathVariable long groupId, @RequestBody SuccessorRequest body) {
    manage.leave(CurrentPrincipal.accountId(), groupId, body.userId());
  }

  @Operation(summary = "Giải tán nhóm, chỉ trưởng nhóm (APP-16 AC-05)")
  @DeleteMapping(GROUP)
  @ResponseStatus(HttpStatus.NO_CONTENT)
  public void dissolve(@PathVariable long groupId) {
    manage.dissolve(CurrentPrincipal.accountId(), groupId);
  }

  @Operation(summary = "Duyệt yêu cầu vào nhóm (APP-16 AC-07)")
  @PostMapping(GROUP + "/join-requests/{requestId}/approve")
  @ResponseStatus(HttpStatus.NO_CONTENT)
  public void approve(@PathVariable long groupId, @PathVariable long requestId) {
    manage.approve(CurrentPrincipal.accountId(), groupId, requestId);
  }

  @Operation(summary = "Từ chối yêu cầu vào nhóm (APP-16 AC-08)")
  @PostMapping(GROUP + "/join-requests/{requestId}/reject")
  @ResponseStatus(HttpStatus.NO_CONTENT)
  public void reject(@PathVariable long groupId, @PathVariable long requestId) {
    manage.reject(CurrentPrincipal.accountId(), groupId, requestId);
  }
}
