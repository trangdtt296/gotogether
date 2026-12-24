package vn.gotogether.stamps.dto.request;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import java.util.List;

/**
 * @param selectedStampIds ảnh chọn theo thứ tự trên poster; {@code null} là quay về ảnh app tự chọn
 *     ("Tự chọn lại", AC-05)
 * @param templateId mẫu poster đã chọn (A3); {@code null} thì giữ mẫu đang lưu
 */
public record PosterSettingRequest(
    @NotNull Long cityId,
    @NotNull Long seasonId,
    @NotNull @Pattern(regexp = "9x16|1x1") String aspect,
    List<Long> selectedStampIds,
    Long templateId) {}
