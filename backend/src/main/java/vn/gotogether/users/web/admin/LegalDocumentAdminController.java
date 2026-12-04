package vn.gotogether.users.web.admin;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.settings.api.LegalDocumentAdminApi.Actor;
import vn.gotogether.settings.api.LegalDocumentType;
import vn.gotogether.shared.security.CurrentPrincipal;
import vn.gotogether.shared.security.RequiresPermission;
import vn.gotogether.shared.web.ApiPaths;
import vn.gotogether.users.dto.request.PublishLegalDocumentRequest;
import vn.gotogether.users.dto.response.LegalDocumentAdminResponse;
import vn.gotogether.users.dto.response.LegalDocumentVersionAdminResponse;
import vn.gotogether.users.service.LegalDocumentAdminService;

/** ADM-26 Điều khoản và chính sách: danh sách phiên bản, đăng phiên bản mới. */
@Tag(name = "Admin – Điều khoản và chính sách")
@RestController
@RequiredArgsConstructor
@RequiresPermission("ADM-26")
public class LegalDocumentAdminController {

  private final LegalDocumentAdminService service;

  @Operation(summary = "Phiên bản của một văn bản và số người đã đồng ý (ADM-26 luồng chính)")
  @GetMapping(ApiPaths.ADMIN + "/legal-documents/{type}")
  public LegalDocumentAdminResponse overview(@PathVariable LegalDocumentType type) {
    return service.overview(type);
  }

  @Operation(summary = "Đăng phiên bản mới (ADM-26 AC-01, V-01, V-02, BR-04)")
  @PostMapping(ApiPaths.ADMIN + "/legal-documents/{type}/versions")
  @ResponseStatus(HttpStatus.CREATED)
  public LegalDocumentVersionAdminResponse publish(
      @PathVariable LegalDocumentType type,
      @Valid @RequestBody PublishLegalDocumentRequest body,
      HttpServletRequest request) {
    Actor actor =
        new Actor(
            CurrentPrincipal.accountId(),
            CurrentPrincipal.adminRole().map(Enum::name).orElse(null),
            request.getRemoteAddr());
    return service.publish(type, body, actor);
  }
}
