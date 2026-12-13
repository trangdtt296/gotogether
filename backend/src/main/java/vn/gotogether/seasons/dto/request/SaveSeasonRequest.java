package vn.gotogether.seasons.dto.request;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.time.LocalDate;
import vn.gotogether.seasons.domain.Season;

/** Biểu mẫu tạo / sửa mùa (ADM-19 thành phần 2). */
public record SaveSeasonRequest(
    @NotNull Long cityId,
    @NotBlank @Size(max = 40) String name,
    @NotNull LocalDate startDate,
    @NotNull @Min(Season.MIN_WEEKS) @Max(Season.MAX_WEEKS) Integer weeks) {}
