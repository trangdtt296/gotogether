package vn.gotogether.moderation.web.publicweb;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.moderation.dto.request.PhotoRemovalForm;
import vn.gotogether.moderation.service.PhotoRemovalRequestService;
import vn.gotogether.shared.security.PublicAccess;
import vn.gotogether.shared.web.ApiPaths;

@Tag(name = "Trang công khai – Gỡ ảnh")
@RestController
@RequiredArgsConstructor
public class PublicPhotoRemovalController {

  private final PhotoRemovalRequestService requests;

  @PublicAccess
  @Operation(summary = "Yêu cầu gỡ ảnh có mặt mình (ADM-24 A1)")
  @PostMapping(
      path = ApiPaths.PUBLIC + "/photo-removal-requests",
      consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
  @ResponseStatus(HttpStatus.NO_CONTENT)
  public void submitPhotoRemovalRequest(
      @Valid @ModelAttribute PhotoRemovalForm form, HttpServletRequest request) {
    requests.submit(form, request.getRemoteAddr());
  }
}
