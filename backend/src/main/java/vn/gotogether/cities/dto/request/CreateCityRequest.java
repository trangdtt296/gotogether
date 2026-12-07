package vn.gotogether.cities.dto.request;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

/**
 * Thêm thành phố (ADM-18 A1). Thành phố mới luôn ở trạng thái Tạm ẩn; tên và mã kiểm tra ở service
 * để trả đúng MSG-A18-04, MSG-A18-05.
 *
 * @param code mã thành phố do admin nhập, không đổi được sau khi tạo
 */
public record CreateCityRequest(
    @NotNull @Size(max = 100) String code,
    @NotNull @Size(max = 100) String name,
    @NotBlank @Size(max = 20) String shortName,
    @NotNull @Min(1) @Max(999) Integer sortOrder,
    @NotBlank @Size(max = 2) String provinceCode) {}
