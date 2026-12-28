package vn.gotogether.stamps.dto.request;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

/**
 * Thêm huy hiệu (ADM-20 BR-09).
 *
 * @param ruleType loại chỉ số; không có tem hiếm (QĐ-65) và Đủ mùa (đã có sẵn, không có ngưỡng)
 */
public record CreateBadgeRequest(
    @NotBlank(message = "Nhập tên huy hiệu.")
        @Size(max = 60, message = "Tên huy hiệu tối đa 60 ký tự.")
        String name,
    @NotBlank(message = "Nhập mô tả cách đạt.")
        @Size(max = 200, message = "Mô tả tối đa 200 ký tự.")
        String description,
    @NotNull(message = "Chọn điều kiện.")
        @Pattern(
            regexp = "STAMP_COUNT|HARD_STAMP_COUNT|CITY_COUNT|CONSECUTIVE_WEEKS|APPROVED_PROPOSALS",
            message = "Chọn điều kiện.")
        String ruleType,
    @NotNull(message = "Nhập ngưỡng.")
        @Min(value = 1, message = "Ngưỡng từ 1 đến 999.")
        @Max(value = 999, message = "Ngưỡng từ 1 đến 999.")
        Integer threshold,
    @NotNull(message = "Chọn hình huy hiệu.") Long stampIconId) {}
