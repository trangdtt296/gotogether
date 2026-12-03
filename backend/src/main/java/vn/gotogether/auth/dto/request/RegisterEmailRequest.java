package vn.gotogether.auth.dto.request;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

/**
 * Đăng ký – Bước 1: gửi mã xác nhận email (APP-49 AC-06). Ô trống, sai định dạng, chưa tích đồng ý
 * được kiểm tra trong nghiệp vụ để trả đúng MSG-49-01 / MSG-49-04 / MSG-49-12.
 *
 * @param email email người dùng nhập (tối đa 254 ký tự, BR-03)
 * @param acceptTerms đã tích "Điều khoản sử dụng và Chính sách quyền riêng tư" (BR-09)
 * @param acceptSensitiveData đã tích "Chính sách dữ liệu nhạy cảm" (BR-09)
 */
public record RegisterEmailRequest(
    @Size(max = 300) String email,
    boolean acceptTerms,
    boolean acceptSensitiveData,
    @NotNull @Valid LoginDeviceRequest device) {}
