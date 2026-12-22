package vn.gotogether.auth.dto.request;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.util.List;
import vn.gotogether.users.api.IdentityProvider;

/**
 * Đăng nhập / đăng ký nhanh bằng Google hoặc Apple (APP-03 A1, A9, AC-06, AC-11).
 *
 * @param idToken ID token hộp đăng nhập Google / Apple trả cho app
 * @param consentDocumentIds phiên bản văn bản đã tích ở bảng đồng ý (A10, AC-12); để trống ở lần
 *     gọi đầu
 * @param restoreAccount người dùng bấm "Khôi phục tài khoản" ở MSG-03-12 (AC-13)
 */
public record SocialLoginRequest(
    @NotNull IdentityProvider provider,
    @NotBlank @Size(max = 8192) String idToken,
    @Size(max = 10) List<Long> consentDocumentIds,
    Boolean restoreAccount,
    @NotNull @Valid LoginDeviceRequest device,
    @Size(max = 8192) String attestationToken) {}
