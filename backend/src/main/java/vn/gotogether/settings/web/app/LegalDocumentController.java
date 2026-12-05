package vn.gotogether.settings.web.app;

import lombok.RequiredArgsConstructor;
import org.springframework.http.CacheControl;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.settings.api.LegalDocumentApi;
import vn.gotogether.settings.api.LegalDocumentType;
import vn.gotogether.settings.dto.response.LegalDocumentResponse;
import vn.gotogether.shared.error.NotFoundException;
import vn.gotogether.shared.security.PublicAccess;
import vn.gotogether.shared.web.ApiPaths;

/**
 * Đọc Điều khoản / Chính sách đang hiệu lực (ADM-26). Không cần đăng nhập vì người chưa có tài
 * khoản đọc trước khi tích đồng ý (A5 của APP-49, AC-08 của APP-03, QĐ-73).
 */
@RestController
@RequestMapping(ApiPaths.PUBLIC)
@RequiredArgsConstructor
public class LegalDocumentController {

  private final LegalDocumentApi legalDocuments;

  @PublicAccess
  @GetMapping("/legal-documents/{type}")
  public ResponseEntity<LegalDocumentResponse> current(@PathVariable LegalDocumentType type) {
    LegalDocumentApi.LegalDocumentContent d =
        legalDocuments
            .currentContent(type)
            .orElseThrow(() -> new NotFoundException("Chưa có văn bản " + type));
    return ResponseEntity.ok()
        // Phiên bản mới có hiệu lực theo giờ: không giữ bản cũ quá lâu
        .cacheControl(CacheControl.noCache())
        .body(
            new LegalDocumentResponse(
                d.id(),
                d.type(),
                d.versionNo(),
                d.versionLabel(),
                d.effectiveAt(),
                d.content(),
                d.contentFormat()));
  }
}
