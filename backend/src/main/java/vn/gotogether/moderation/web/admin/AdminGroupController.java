package vn.gotogether.moderation.web.admin;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletRequest;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.http.CacheControl;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.moderation.dto.request.HideGroupAvatarRequest;
import vn.gotogether.moderation.dto.request.RenameGroupByAdminRequest;
import vn.gotogether.moderation.dto.response.AdminGroupCity;
import vn.gotogether.moderation.dto.response.AdminGroupDetail;
import vn.gotogether.moderation.dto.response.AdminGroupRow;
import vn.gotogether.moderation.dto.response.GroupCompletionRow;
import vn.gotogether.moderation.service.AdminGroupService;
import vn.gotogether.moderation.service.ModerationReviewService.Actor;
import vn.gotogether.moderation.service.ModerationReviewService.Photo;
import vn.gotogether.shared.security.CurrentPrincipal;
import vn.gotogether.shared.security.RequiresPermission;
import vn.gotogether.shared.web.ApiPaths;
import vn.gotogether.shared.web.PageResponse;

/** ADM-17 Nhóm. */
@Tag(name = "Admin – Nhóm")
@RestController
@RequiredArgsConstructor
@RequiresPermission("ADM-17")
public class AdminGroupController {

  private static final String BASE = ApiPaths.ADMIN + "/groups";
  private static final String GROUP = BASE + "/{groupId}";

  private final AdminGroupService service;

  @Operation(summary = "Tìm nhóm theo tên, mã 6 ký tự, thành phố (ADM-17 luồng chính 1)")
  @GetMapping(BASE)
  public PageResponse<AdminGroupRow> search(
      @RequestParam(defaultValue = "") String q,
      @RequestParam(required = false) Long cityId,
      @RequestParam(defaultValue = "1") int page,
      @RequestParam(defaultValue = "10") int size) {
    return service.search(q, cityId, page, size);
  }

  @Operation(summary = "Thành phố cho bộ lọc (ADM-17 luồng chính 1)")
  @GetMapping(BASE + "/cities")
  public List<AdminGroupCity> cities() {
    return service.cities();
  }

  @Operation(summary = "Chi tiết nhóm (ADM-17 luồng chính 2, AT-01)")
  @GetMapping(GROUP)
  public AdminGroupDetail detail(@PathVariable long groupId) {
    return service.detail(groupId);
  }

  @Operation(summary = "Tab Lượt hoàn thành của nhóm (ADM-17 luồng chính 2)")
  @GetMapping(GROUP + "/completions")
  public PageResponse<GroupCompletionRow> completions(
      @PathVariable long groupId,
      @RequestParam(defaultValue = "1") int page,
      @RequestParam(defaultValue = "10") int size) {
    return service.completions(groupId, page, size);
  }

  @Operation(summary = "Ảnh kép của một lượt hoàn thành (ADM-17 AC-02, BR-06)")
  @GetMapping(GROUP + "/completions/{completionId}/photo")
  public ResponseEntity<byte[]> completionPhoto(
      @PathVariable long groupId, @PathVariable long completionId) {
    Photo photo = service.completionPhoto(groupId, completionId);
    // Không lưu đệm: ảnh bị ẩn ở ADM-15 thì trình duyệt không mở lại được
    return ResponseEntity.ok()
        .cacheControl(CacheControl.noStore())
        .contentType(MediaType.parseMediaType(photo.contentType()))
        .body(photo.bytes());
  }

  @Operation(summary = "Đặt lại tên nhóm vi phạm (ADM-17 AC-01)")
  @PostMapping(GROUP + "/rename")
  public AdminGroupDetail rename(
      @PathVariable long groupId,
      @RequestBody RenameGroupByAdminRequest body,
      HttpServletRequest request) {
    return service.rename(groupId, body.name(), body.reason(), actor(request));
  }

  @Operation(summary = "Ẩn ảnh nhóm vi phạm (ADM-17 AC-01)")
  @PostMapping(GROUP + "/hide-avatar")
  public AdminGroupDetail hideAvatar(
      @PathVariable long groupId,
      @RequestBody HideGroupAvatarRequest body,
      HttpServletRequest request) {
    return service.hideAvatar(groupId, body.reason(), actor(request));
  }

  private static Actor actor(HttpServletRequest request) {
    return new Actor(
        CurrentPrincipal.accountId(),
        CurrentPrincipal.adminRole().map(Enum::name).orElse(null),
        request.getRemoteAddr());
  }
}
