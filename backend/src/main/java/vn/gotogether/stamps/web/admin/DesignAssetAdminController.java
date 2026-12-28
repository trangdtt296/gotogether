package vn.gotogether.stamps.web.admin;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import vn.gotogether.shared.security.CurrentPrincipal;
import vn.gotogether.shared.security.RequiresPermission;
import vn.gotogether.shared.web.ApiPaths;
import vn.gotogether.stamps.dto.request.CreateBadgeRequest;
import vn.gotogether.stamps.dto.request.EnabledRequest;
import vn.gotogether.stamps.dto.request.PosterTemplateForm;
import vn.gotogether.stamps.dto.request.SaveBadgeRequest;
import vn.gotogether.stamps.dto.request.SavePosterTemplateRequest;
import vn.gotogether.stamps.dto.request.SaveStampIconRequest;
import vn.gotogether.stamps.dto.request.StampIconForm;
import vn.gotogether.stamps.dto.response.AdminBadge;
import vn.gotogether.stamps.dto.response.AdminPosterTemplate;
import vn.gotogether.stamps.dto.response.AdminStampIcon;
import vn.gotogether.stamps.service.DesignAssetService;
import vn.gotogether.stamps.service.DesignAssetService.Actor;
import vn.gotogether.stamps.service.StampIconService;

/** ADM-20 Mẫu poster, tem và huy hiệu: vai trò Quản trị, Nội dung. */
@Tag(name = "Admin – Mẫu poster và huy hiệu")
@RestController
@RequiredArgsConstructor
@RequiresPermission("ADM-20")
public class DesignAssetAdminController {

  private static final String TEMPLATES = ApiPaths.ADMIN + "/poster-templates";
  private static final String BADGES = ApiPaths.ADMIN + "/badges";

  private static final String STAMP_ICONS = ApiPaths.ADMIN + "/stamp-icons";

  private final DesignAssetService service;
  private final StampIconService stampIcons;

  @Operation(summary = "Danh sách mẫu poster (ADM-20 luồng chính 1)")
  @GetMapping(TEMPLATES)
  public List<AdminPosterTemplate> templates() {
    return service.templates();
  }

  @Operation(summary = "Tải lên mẫu poster mới, ở trạng thái Tắt (ADM-20 AC-01, V-01)")
  @PostMapping(path = TEMPLATES, consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
  @ResponseStatus(HttpStatus.CREATED)
  public AdminPosterTemplate addTemplate(
      @Valid @ModelAttribute PosterTemplateForm form, HttpServletRequest request) {
    return service.addTemplate(form, actor(request));
  }

  @Operation(summary = "Sửa tên, màu chữ của mẫu đã tải lên (ADM-20)")
  @PutMapping(TEMPLATES + "/{id}")
  public AdminPosterTemplate updateTemplate(
      @PathVariable long id,
      @Valid @RequestBody SavePosterTemplateRequest body,
      HttpServletRequest request) {
    return service.updateTemplate(id, body, actor(request));
  }

  @Operation(summary = "Bật hoặc tắt mẫu poster (ADM-20 AC-01, BR-01)")
  @PutMapping(TEMPLATES + "/{id}/enabled")
  public AdminPosterTemplate setTemplateEnabled(
      @PathVariable long id, @Valid @RequestBody EnabledRequest body, HttpServletRequest request) {
    return service.setTemplateEnabled(id, body.enabled(), actor(request));
  }

  @Operation(summary = "Xóa mẫu poster đã tải lên (ADM-20 AC-04, BR-10)")
  @DeleteMapping(TEMPLATES + "/{id}")
  @ResponseStatus(HttpStatus.NO_CONTENT)
  public void deleteTemplate(@PathVariable long id, HttpServletRequest request) {
    service.deleteTemplate(id, actor(request));
  }

  @Operation(summary = "Danh sách hình tem (ADM-20 luồng chính 2)")
  @GetMapping(STAMP_ICONS)
  public List<AdminStampIcon> stampIcons() {
    return stampIcons.icons();
  }

  @Operation(summary = "Thêm hình tem, ở trạng thái Tắt (ADM-20 AC-02, V-03)")
  @PostMapping(path = STAMP_ICONS, consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
  @ResponseStatus(HttpStatus.CREATED)
  public AdminStampIcon addStampIcon(
      @Valid @ModelAttribute StampIconForm form, HttpServletRequest request) {
    return stampIcons.add(form, actor(request));
  }

  @Operation(summary = "Đổi tên hình tem đã tải lên (ADM-20 AC-02)")
  @PutMapping(STAMP_ICONS + "/{id}")
  public AdminStampIcon renameStampIcon(
      @PathVariable long id,
      @Valid @RequestBody SaveStampIconRequest body,
      HttpServletRequest request) {
    return stampIcons.rename(id, body.name(), actor(request));
  }

  @Operation(summary = "Bật hoặc tắt hình tem (ADM-20 BR-07)")
  @PutMapping(STAMP_ICONS + "/{id}/enabled")
  public AdminStampIcon setStampIconEnabled(
      @PathVariable long id, @Valid @RequestBody EnabledRequest body, HttpServletRequest request) {
    return stampIcons.setEnabled(id, body.enabled(), actor(request));
  }

  @Operation(summary = "Xóa hình tem đã tải lên, chưa nơi nào dùng (ADM-20 AC-04, BR-10)")
  @DeleteMapping(STAMP_ICONS + "/{id}")
  @ResponseStatus(HttpStatus.NO_CONTENT)
  public void deleteStampIcon(@PathVariable long id, HttpServletRequest request) {
    stampIcons.delete(id, actor(request));
  }

  @Operation(summary = "Danh sách huy hiệu, không gồm tem hiếm (ADM-20 luồng chính 3, BR-02)")
  @GetMapping(BADGES)
  public List<AdminBadge> badges() {
    return service.badges();
  }

  @Operation(summary = "Thêm huy hiệu, ở trạng thái Tắt (ADM-20 AC-03, BR-09)")
  @PostMapping(BADGES)
  @ResponseStatus(HttpStatus.CREATED)
  public AdminBadge addBadge(
      @Valid @RequestBody CreateBadgeRequest body, HttpServletRequest request) {
    return service.addBadge(body, actor(request));
  }

  @Operation(summary = "Sửa tên, mô tả, ngưỡng, hình, bật / tắt huy hiệu (ADM-20 BR-04, BR-09)")
  @PutMapping(BADGES + "/{id}")
  public AdminBadge updateBadge(
      @PathVariable long id,
      @Valid @RequestBody SaveBadgeRequest body,
      HttpServletRequest request) {
    return service.updateBadge(id, body, actor(request));
  }

  @Operation(summary = "Xóa huy hiệu admin thêm, chưa ai nhận (ADM-20 AC-04, BR-10)")
  @DeleteMapping(BADGES + "/{id}")
  @ResponseStatus(HttpStatus.NO_CONTENT)
  public void deleteBadge(@PathVariable long id, HttpServletRequest request) {
    service.deleteBadge(id, actor(request));
  }

  private static Actor actor(HttpServletRequest request) {
    return new Actor(
        String.valueOf(CurrentPrincipal.accountId()),
        CurrentPrincipal.adminRole().map(Enum::name).orElse(null),
        request.getRemoteAddr());
  }
}
