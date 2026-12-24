package vn.gotogether.stamps.dto.request;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import org.springframework.web.multipart.MultipartFile;

/**
 * Biểu mẫu tải lên mẫu poster (ADM-20 AC-01).
 *
 * @param textTone màu chữ trên ảnh nền: {@code DARK} cho nền sáng, {@code LIGHT} cho nền tối
 * @param portrait ảnh nền khổ 9:16
 * @param square ảnh nền khổ 1:1
 */
public record PosterTemplateForm(
    @NotBlank(message = "Nhập tên mẫu.") @Size(max = 30, message = "Tên mẫu tối đa 30 ký tự.")
        String name,
    @NotNull(message = "Chọn màu chữ.") @Pattern(regexp = "DARK|LIGHT") String textTone,
    MultipartFile portrait,
    MultipartFile square) {}
