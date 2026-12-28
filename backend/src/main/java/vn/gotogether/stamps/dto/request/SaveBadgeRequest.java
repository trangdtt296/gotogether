package vn.gotogether.stamps.dto.request;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

/**
 * Sửa huy hiệu (ADM-20 BR-04). Loại chỉ số cố định từ lúc tạo.
 *
 * @param threshold ngưỡng đạt; bỏ qua với huy hiệu "Đủ mùa" vì tính theo số tuần của mùa (QĐ-74)
 * @param stampIconId hình chọn từ danh sách hình tem; chỉ huy hiệu có sẵn được bỏ trống (BR-09)
 */
public record SaveBadgeRequest(
    @NotBlank(message = "Nhập tên huy hiệu.")
        @Size(max = 60, message = "Tên huy hiệu tối đa 60 ký tự.")
        String name,
    @NotBlank(message = "Nhập mô tả cách đạt.")
        @Size(max = 200, message = "Mô tả tối đa 200 ký tự.")
        String description,
    @NotNull(message = "Nhập ngưỡng.")
        @Min(value = 1, message = "Ngưỡng từ 1 đến 999.")
        @Max(value = 999, message = "Ngưỡng từ 1 đến 999.")
        Integer threshold,
    @NotNull Boolean enabled,
    Long stampIconId) {}
