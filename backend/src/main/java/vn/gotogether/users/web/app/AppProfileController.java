package vn.gotogether.users.web.app;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestPart;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;
import vn.gotogether.shared.security.AuthenticatedAccess;
import vn.gotogether.shared.security.CurrentPrincipal;
import vn.gotogether.shared.web.ApiPaths;
import vn.gotogether.users.dto.request.CompleteProfileRequest;
import vn.gotogether.users.dto.request.UpdateProfileRequest;
import vn.gotogether.users.dto.response.AvatarUploadResponse;
import vn.gotogether.users.dto.response.MeOverviewResponse;
import vn.gotogether.users.dto.response.ProfileResponse;
import vn.gotogether.users.service.ProfileService;

/** Hồ sơ của người đang đăng nhập (APP-05 Tạo hồ sơ). */
@Tag(name = "App – Hồ sơ")
@RestController
@RequiredArgsConstructor
@AuthenticatedAccess
public class AppProfileController {

  private final ProfileService profiles;

  @Operation(summary = "Hồ sơ hiện tại, kèm tên và ảnh điền sẵn từ Google (APP-05 BR-06, A2)")
  @GetMapping(ApiPaths.APP + "/me/profile")
  public ProfileResponse get() {
    return profiles.get(CurrentPrincipal.accountId());
  }

  @Operation(summary = "Nội dung tab Tôi: tên, ảnh, thành phố, ngày tham gia, 3 ô số (APP-40)")
  @GetMapping(ApiPaths.APP + "/me/overview")
  public MeOverviewResponse overview() {
    return profiles.overview(CurrentPrincipal.accountId());
  }

  @Operation(summary = "Tải ảnh đại diện lên ngay khi chọn (APP-05 A1, BR-05, V-08)")
  @PostMapping(path = ApiPaths.APP + "/me/avatar", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
  @ResponseStatus(HttpStatus.CREATED)
  public AvatarUploadResponse uploadAvatar(@RequestPart("file") MultipartFile file) {
    return new AvatarUploadResponse(profiles.uploadAvatar(CurrentPrincipal.accountId(), file));
  }

  @Operation(summary = "Lưu hồ sơ ở lần đăng nhập đầu (APP-05 AC-08, BR-01, BR-07)")
  @PutMapping(ApiPaths.APP + "/me/profile")
  public ProfileResponse complete(@RequestBody CompleteProfileRequest body) {
    return profiles.complete(CurrentPrincipal.accountId(), body);
  }

  @Operation(
      summary = "Sửa hồ sơ: tên, giới tính, thành phố chính, ảnh; không sửa ngày sinh (APP-41)")
  @PatchMapping(ApiPaths.APP + "/me/profile")
  public ProfileResponse update(@RequestBody UpdateProfileRequest body) {
    return profiles.update(CurrentPrincipal.accountId(), body);
  }
}
