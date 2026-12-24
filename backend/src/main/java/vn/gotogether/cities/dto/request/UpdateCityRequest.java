package vn.gotogether.cities.dto.request;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

/** Sửa thông tin thành phố (ADM-18): tên, tỉnh / thành. */
public record UpdateCityRequest(
    @NotNull @Size(max = 100) String name, @NotBlank @Size(max = 2) String provinceCode) {}
