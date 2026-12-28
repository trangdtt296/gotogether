package vn.gotogether.stamps.dto.request;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import org.springframework.web.multipart.MultipartFile;

/** Biểu mẫu thêm hình tem (ADM-20 AC-02). */
public record StampIconForm(
    @NotBlank(message = "Nhập tên hình.") @Size(max = 30, message = "Tên hình tối đa 30 ký tự.")
        String name,
    MultipartFile image) {}
