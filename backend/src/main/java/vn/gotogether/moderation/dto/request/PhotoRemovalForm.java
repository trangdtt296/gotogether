package vn.gotogether.moderation.dto.request;

import jakarta.validation.constraints.NotNull;
import java.util.List;
import java.util.UUID;
import org.springframework.web.multipart.MultipartFile;

/**
 * Yêu cầu gỡ ảnh có mặt mình (ADM-24 A1). Email, mô tả, ảnh kiểm tra ở service để trả đúng mã MSG.
 *
 * @param requestId mã lần gửi do trang web sinh; gửi lại cùng mã không tạo thêm yêu cầu
 */
public record PhotoRemovalForm(
    @NotNull UUID requestId, String email, String description, List<MultipartFile> photos) {}
