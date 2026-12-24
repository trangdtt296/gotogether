package vn.gotogether.stamps.dto.request;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

/**
 * Tên và màu chữ của mẫu poster (ADM-20).
 *
 * @param textTone màu chữ trên ảnh nền: {@code DARK} cho nền sáng, {@code LIGHT} cho nền tối
 */
public record SavePosterTemplateRequest(
    @NotBlank(message = "Nhập tên mẫu.") @Size(max = 30, message = "Tên mẫu tối đa 30 ký tự.")
        String name,
    @NotNull(message = "Chọn màu chữ.") @Pattern(regexp = "DARK|LIGHT") String textTone) {}
