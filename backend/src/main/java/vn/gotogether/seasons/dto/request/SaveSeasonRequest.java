package vn.gotogether.seasons.dto.request;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.time.LocalDate;

/** Biểu mẫu tạo / sửa mùa (ADM-19 thành phần 2). */
public record SaveSeasonRequest(
    @NotBlank @Size(max = 40) String name, @NotNull LocalDate startDate) {}
