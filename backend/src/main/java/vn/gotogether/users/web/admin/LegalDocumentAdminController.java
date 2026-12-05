package vn.gotogether.users.web.admin;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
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
import vn.gotogether.settings.api.LegalDocumentAdminApi.Actor;
import vn.gotogether.settings.api.LegalDocumentType;
import vn.gotogether.shared.security.CurrentPrincipal;
import vn.gotogether.shared.security.RequiresPermission;
import vn.gotogether.shared.web.ApiPaths;
import vn.gotogether.users.dto.request.PublishLegalDocumentRequest;
import vn.gotogether.users.dto.request.SaveLegalDocumentDraftRequest;
import vn.gotogether.users.dto.response.CancelLegalDocumentResponse;
import vn.gotogether.users.dto.response.LegalDocumentAdminResponse;
import vn.gotogether.users.dto.response.LegalDocumentDraftAdminResponse;
import vn.gotogether.users.dto.response.LegalDocumentVersionAdminResponse;
import vn.gotogether.users.service.LegalDocumentAdminService;

/**
 * ADM-26 Điều khoản và chính sách: danh sách phiên bản và bản nháp, lưu / xóa nháp, đăng phiên bản
 * mới, hủy lịch.
 */
@Tag(name = "Admin – Điều khoản và chính sách")
@RestController
@RequiredArgsConstructor
@RequiresPermission("ADM-26")
public class LegalDocumentAdminController {

  private static final String BASE = ApiPaths.ADMIN + "/legal-documents/{type}";

  private final LegalDocumentAdminService service;

  @Operation(summary = "Bản nháp, phiên bản và số người đã đồng ý của một văn bản (ADM-26)")
  @GetMapping(BASE)
  public LegalDocumentAdminResponse overview(@PathVariable LegalDocumentType type) {
    return service.overview(type);
  }

  @Operation(summary = "Tạo bản nháp phiên bản mới (ADM-26)")
  @PostMapping(BASE + "/drafts")
  @ResponseStatus(HttpStatus.CREATED)
  public LegalDocumentDraftAdminResponse createDraft(
      @PathVariable LegalDocumentType type,
      @Valid @RequestBody SaveLegalDocumentDraftRequest body) {
    return service.saveDraft(type, null, body);
  }

  @Operation(summary = "Lưu bản nháp (ADM-26)")
  @PutMapping(BASE + "/drafts/{draftId}")
  public LegalDocumentDraftAdminResponse updateDraft(
      @PathVariable LegalDocumentType type,
      @PathVariable long draftId,
      @Valid @RequestBody SaveLegalDocumentDraftRequest body) {
    return service.saveDraft(type, draftId, body);
  }

  @Operation(summary = "Xóa bản nháp (ADM-26)")
  @DeleteMapping(BASE + "/drafts/{draftId}")
  @ResponseStatus(HttpStatus.NO_CONTENT)
  public void deleteDraft(@PathVariable LegalDocumentType type, @PathVariable long draftId) {
    service.deleteDraft(type, draftId);
  }

  @Operation(summary = "Đăng phiên bản mới (ADM-26 AC-01, V-01, V-02, BR-04)")
  @PostMapping(BASE + "/versions")
  @ResponseStatus(HttpStatus.CREATED)
  public LegalDocumentVersionAdminResponse publish(
      @PathVariable LegalDocumentType type,
      @Valid @RequestBody PublishLegalDocumentRequest body,
      HttpServletRequest request) {
    return service.publish(type, body, actor(request));
  }

  @Operation(
      summary =
          "Hủy lịch phiên bản mới nhất chưa tới giờ hiệu lực, nội dung chuyển về bản nháp"
              + " (MSG-A26-07, BR-04)")
  @DeleteMapping(BASE + "/versions/{versionId}")
  public CancelLegalDocumentResponse cancel(
      @PathVariable LegalDocumentType type,
      @PathVariable long versionId,
      HttpServletRequest request) {
    return service.cancel(type, versionId, actor(request));
  }

  private static Actor actor(HttpServletRequest request) {
    return new Actor(
        CurrentPrincipal.accountId(),
        CurrentPrincipal.adminRole().map(Enum::name).orElse(null),
        request.getRemoteAddr());
  }
}
