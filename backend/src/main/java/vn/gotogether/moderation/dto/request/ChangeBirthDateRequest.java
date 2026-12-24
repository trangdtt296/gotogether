package vn.gotogether.moderation.dto.request;

import jakarta.validation.constraints.NotNull;
import java.time.LocalDate;

/**
 * Sửa ngày sinh (ADM-16 A2).
 *
 * @param reportId báo cáo APP-43 của chính người này đã được xác minh
 */
public record ChangeBirthDateRequest(LocalDate birthDate, @NotNull Long reportId) {}
