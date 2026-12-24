package vn.gotogether.cities.dto.request;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

/**
 * Thêm thành phố (ADM-18 A1). Thêm xong là người chơi chọn được; mã kiểm tra ở service để trả đúng
 * MSG-A18-05. Tên lấy theo tỉnh (BR-05).
 *
 * @param code mã thành phố do admin nhập, không đổi được sau khi tạo
 */
public record CreateCityRequest(
    @NotNull @Size(max = 100) String code, @NotBlank @Size(max = 2) String provinceCode) {}
