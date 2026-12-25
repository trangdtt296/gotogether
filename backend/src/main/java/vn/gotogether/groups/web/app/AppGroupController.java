package vn.gotogether.groups.web.app;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestPart;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;
import vn.gotogether.groups.dto.request.CreateGroupRequest;
import vn.gotogether.groups.dto.request.JoinGroupRequest;
import vn.gotogether.groups.dto.response.CreateGroupOptionsResponse;
import vn.gotogether.groups.dto.response.CreateGroupResponse;
import vn.gotogether.groups.dto.response.GroupAvatarUploadResponse;
import vn.gotogether.groups.dto.response.GroupDetailResponse;
import vn.gotogether.groups.dto.response.GroupInviteResponse;
import vn.gotogether.groups.dto.response.GroupPreviewResponse;
import vn.gotogether.groups.dto.response.LeadershipHandoverResponse;
import vn.gotogether.groups.dto.response.MyGroupsResponse;
import vn.gotogether.groups.service.CreateGroupService;
import vn.gotogether.groups.service.GroupDetailService;
import vn.gotogether.groups.service.GroupInviteService;
import vn.gotogether.groups.service.JoinGroupService;
import vn.gotogether.groups.service.LeadershipHandoverService;
import vn.gotogether.groups.service.MyGroupService;
import vn.gotogether.shared.security.AuthenticatedAccess;
import vn.gotogether.shared.security.CurrentPrincipal;
import vn.gotogether.shared.web.ApiPaths;

/** Nhóm của người đang đăng nhập (APP-11 tới APP-15). */
@Tag(name = "App – Nhóm")
@RestController
@RequiredArgsConstructor
@AuthenticatedAccess
public class AppGroupController {

  private final MyGroupService groups;
  private final CreateGroupService creation;
  private final GroupInviteService invites;
  private final JoinGroupService joining;
  private final GroupDetailService details;
  private final LeadershipHandoverService handovers;

  @Operation(summary = "Thành phố còn trống và đã có nhóm để tạo nhóm (APP-12 BR-07, A2)")
  @GetMapping(ApiPaths.APP + "/groups/create-options")
  public CreateGroupOptionsResponse createOptions() {
    return creation.options(CurrentPrincipal.accountId());
  }

  @Operation(summary = "Tải ảnh nhóm trước khi tạo nhóm (APP-12 BR-02, V-04)")
  @PostMapping(
      path = ApiPaths.APP + "/groups/avatar",
      consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
  @ResponseStatus(HttpStatus.CREATED)
  public GroupAvatarUploadResponse uploadAvatar(@RequestPart("file") MultipartFile file) {
    return new GroupAvatarUploadResponse(creation.uploadAvatar(file));
  }

  @Operation(summary = "Tạo nhóm, người tạo là trưởng nhóm (APP-12 AC-03)")
  @PostMapping(ApiPaths.APP + "/groups")
  @ResponseStatus(HttpStatus.CREATED)
  public CreateGroupResponse create(@RequestBody CreateGroupRequest body) {
    return creation.create(CurrentPrincipal.accountId(), body);
  }

  @Operation(summary = "Trang chung của nhóm, chỉ thành viên xem được (APP-15)")
  @GetMapping(ApiPaths.APP + "/groups/{groupId}")
  public GroupDetailResponse detail(@PathVariable long groupId) {
    return details.detail(CurrentPrincipal.accountId(), groupId);
  }

  @Operation(summary = "Mã mời của nhóm, chỉ thành viên xem được (APP-13)")
  @GetMapping(ApiPaths.APP + "/groups/{groupId}/invite")
  public GroupInviteResponse invite(@PathVariable long groupId) {
    return invites.invite(CurrentPrincipal.accountId(), groupId);
  }

  @Operation(summary = "Xem trước nhóm theo mã mời (APP-14 AC-02)")
  @PostMapping(ApiPaths.APP + "/groups/join-preview")
  public GroupPreviewResponse joinPreview(@RequestBody JoinGroupRequest body) {
    return joining.preview(CurrentPrincipal.accountId(), body);
  }

  @Operation(summary = "Gửi yêu cầu tham gia nhóm (APP-14 AC-01)")
  @PostMapping(ApiPaths.APP + "/groups/join-requests")
  @ResponseStatus(HttpStatus.CREATED)
  public GroupPreviewResponse requestJoin(@RequestBody JoinGroupRequest body) {
    return joining.request(CurrentPrincipal.accountId(), body);
  }

  @Operation(summary = "Nhóm đang tham gia, kèm tiến độ tuần, điểm và hạng mùa (APP-11)")
  @GetMapping(ApiPaths.APP + "/me/groups")
  public MyGroupsResponse myGroups() {
    return groups.list(CurrentPrincipal.accountId());
  }

  @Operation(summary = "Ai nhận quyền trưởng nhóm nếu xóa tài khoản (APP-42 BR-07)")
  @GetMapping(ApiPaths.APP + "/me/leadership-handovers")
  public List<LeadershipHandoverResponse> leadershipHandovers() {
    return handovers.preview(CurrentPrincipal.accountId());
  }
}
