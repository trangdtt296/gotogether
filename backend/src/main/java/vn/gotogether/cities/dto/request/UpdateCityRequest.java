package vn.gotogether.cities.dto.request;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

/** Sửa thông tin thành phố (ADM-18): tỉnh / thành; tên lấy theo tỉnh (BR-05). */
public record UpdateCityRequest(@NotBlank @Size(max = 2) String provinceCode) {}
