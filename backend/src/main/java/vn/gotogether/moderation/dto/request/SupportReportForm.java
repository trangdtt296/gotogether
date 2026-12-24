package vn.gotogether.moderation.dto.request;

import jakarta.validation.constraints.NotNull;
import java.util.List;
import java.util.UUID;
import org.springframework.web.multipart.MultipartFile;

/**
 * Biểu mẫu báo cáo (APP-43). Danh mục, mô tả, ảnh kiểm tra ở service để trả đúng mã MSG.
 *
 * @param requestId mã lần gửi do app sinh; gửi lại cùng mã trả về báo cáo đã tạo (E2)
 * @param appVersion cùng {@code osVersion}, {@code deviceModel}: app tự gửi kèm (BR-05)
 */
public record SupportReportForm(
    @NotNull UUID requestId,
    String category,
    String description,
    String appVersion,
    String osVersion,
    String deviceModel,
    List<MultipartFile> photos) {}
