package vn.gotogether.proposals.dto.request;

import jakarta.validation.constraints.Pattern;

/**
 * Gửi mới hoặc gửi lại đề xuất (APP-29). Độ dài, địa điểm, từ cấm kiểm tra ở service để trả đúng mã
 * MSG.
 *
 * @param free {@code true} là "Tự do trong thành phố", khi đó bỏ qua tọa độ
 */
public record SaveProposalRequest(
    String title,
    String description,
    long cityId,
    boolean free,
    Double latitude,
    Double longitude,
    String address,
    @Pattern(regexp = "EASY|MEDIUM|HARD") String difficulty,
    boolean showName) {}
