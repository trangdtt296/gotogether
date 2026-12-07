package vn.gotogether.cities.dto.request;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import vn.gotogether.cities.domain.CityStatus;

/** Sửa thông tin thành phố (ADM-18): tên, tên ngắn, thứ tự hiển thị, trạng thái, tỉnh / thành. */
public record UpdateCityRequest(
    @NotNull @Size(max = 100) String name,
    @NotBlank @Size(max = 20) String shortName,
    @NotNull @Min(1) @Max(999) Integer sortOrder,
    @NotNull CityStatus status,
    @NotBlank @Size(max = 2) String provinceCode) {}
