package vn.gotogether.moderation.web.admin;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import jakarta.validation.constraints.Pattern;
import java.time.Duration;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.http.CacheControl;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.moderation.dto.request.ModerationCompletionRequest;
import vn.gotogether.moderation.dto.request.ModerationDecisionRequest;
import vn.gotogether.moderation.dto.request.ModerationNoteRequest;
import vn.gotogether.moderation.dto.response.ModerationItemDetail;
import vn.gotogether.moderation.dto.response.ModerationItemRow;
import vn.gotogether.moderation.dto.response.ModerationPendingCounts;
import vn.gotogether.moderation.dto.response.ReportedCompletion;
import vn.gotogether.moderation.service.ModerationReviewService;
import vn.gotogether.moderation.service.ModerationReviewService.Actor;
import vn.gotogether.moderation.service.ModerationReviewService.Photo;
import vn.gotogether.shared.security.CurrentPrincipal;
import vn.gotogether.shared.security.RequiresPermission;
import vn.gotogether.shared.web.ApiPaths;
import vn.gotogether.shared.web.PageResponse;

/** ADM-15 Báo cáo vi phạm. Vai trò Quản trị, Kiểm duyệt. */
@Tag(name = "Admin – Báo cáo vi phạm")
@RestController
@RequiredArgsConstructor
@RequiresPermission("ADM-15")
public class AdminModerationController {

  private static final String BASE = ApiPaths.ADMIN + "/moderation";
  private static final String ITEM = BASE + "/items/{itemId}";

  private final ModerationReviewService service;

  @Operation(summary = "Số mục chờ của mỗi tab (ADM-15 luồng chính 1)")
  @GetMapping(BASE + "/pending-counts")
  public ModerationPendingCounts pendingCounts() {
    return service.pendingCounts();
  }

  @Operation(summary = "Hàng chờ báo cáo, Sự cố an toàn ở đầu (ADM-15 luồng chính 1)")
  @GetMapping(BASE + "/items")
  public PageResponse<ModerationItemRow> search(
      @RequestParam(defaultValue = "USER_REPORT") @Pattern(regexp = "USER_REPORT|PHOTO_REMOVAL")
          String queue,
      @RequestParam(defaultValue = "PENDING")
          @Pattern(regexp = "PENDING|NEW|IN_PROGRESS|RESPONDED|CLOSED|ALL")
          String status,
      @RequestParam(defaultValue = "1") int page,
      @RequestParam(defaultValue = "10") int size) {
    return service.search(queue, status, CurrentPrincipal.accountId(), page, size);
  }

  @Operation(summary = "Mở một mục và giữ để xử lý; gọi lại định kỳ (ADM-15 luồng chính 2, E1)")
  @PostMapping(ITEM + "/review")
  public ModerationItemDetail open(@PathVariable long itemId) {
    return service.open(itemId, CurrentPrincipal.accountId());
  }

  @Operation(summary = "Rời mục, cho người khác xử lý (ADM-15 E1)")
  @DeleteMapping(ITEM + "/review")
  @ResponseStatus(HttpStatus.NO_CONTENT)
  public void close(@PathVariable long itemId) {
    service.close(itemId, CurrentPrincipal.accountId());
  }

  @Operation(summary = "Lưu ghi chú nội bộ (ADM-15 STT 4)")
  @PutMapping(ITEM + "/note")
  public ModerationItemDetail saveNote(
      @PathVariable long itemId,
      @Valid @RequestBody ModerationNoteRequest body,
      HttpServletRequest request) {
    return service.saveNote(itemId, body.note(), actor(request));
  }

  @Operation(summary = "Tìm lượt hoàn thành theo tên nhóm hoặc mã nhóm (ADM-15 A5)")
  @GetMapping(BASE + "/completions")
  public List<ReportedCompletion> searchCompletions(@RequestParam String q) {
    return service.searchCompletions(q);
  }

  @Operation(summary = "Gắn hoặc bỏ gắn lượt hoàn thành bị báo cáo (ADM-15 A5)")
  @PutMapping(ITEM + "/completion")
  public ModerationItemDetail linkCompletion(
      @PathVariable long itemId,
      @RequestBody ModerationCompletionRequest body,
      HttpServletRequest request) {
    return service.linkCompletion(itemId, body.completionId(), actor(request));
  }

  @Operation(summary = "Chuyển báo cáo sang tab Yêu cầu gỡ ảnh (ADM-15 A6)")
  @PostMapping(ITEM + "/photo-removal")
  public ModerationItemDetail moveToPhotoRemoval(
      @PathVariable long itemId, HttpServletRequest request) {
    return service.moveToPhotoRemoval(itemId, actor(request));
  }

  @Operation(summary = "Xác nhận xử lý (ADM-15 AC-01)")
  @PostMapping(ITEM + "/decision")
  public ModerationItemDetail decide(
      @PathVariable long itemId,
      @Valid @RequestBody ModerationDecisionRequest body,
      HttpServletRequest request) {
    return service.decide(itemId, body, actor(request));
  }

  @Operation(summary = "Ảnh đính kèm của báo cáo (ADM-15 luồng chính 2)")
  @GetMapping(ITEM + "/attachments/{attachmentId}")
  public ResponseEntity<byte[]> attachment(
      @PathVariable long itemId, @PathVariable long attachmentId) {
    return image(service.attachment(itemId, attachmentId));
  }

  @Operation(summary = "Ảnh kép của lượt đang gắn với báo cáo (ADM-15 luồng chính 2)")
  @GetMapping(ITEM + "/completion-photo")
  public ResponseEntity<byte[]> completionPhoto(@PathVariable long itemId) {
    return image(service.completionPhoto(itemId));
  }

  private static ResponseEntity<byte[]> image(Photo photo) {
    return ResponseEntity.ok()
        .cacheControl(CacheControl.maxAge(Duration.ofHours(1)).cachePrivate())
        .contentType(MediaType.parseMediaType(photo.contentType()))
        .body(photo.bytes());
  }

  private static Actor actor(HttpServletRequest request) {
    return new Actor(
        CurrentPrincipal.accountId(),
        CurrentPrincipal.adminRole().map(Enum::name).orElse(null),
        request.getRemoteAddr());
  }
}
