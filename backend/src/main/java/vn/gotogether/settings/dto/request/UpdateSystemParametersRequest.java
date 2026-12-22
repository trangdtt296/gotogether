package vn.gotogether.settings.dto.request;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.util.List;

/** ADM-22: chỉ gửi những gì thay đổi. Danh sách từ để {@code null} nghĩa là không đổi. */
public record UpdateSystemParametersRequest(
    @NotNull @Size(max = 100) List<@Valid @NotNull Change> changes,
    @Size(max = 2000) List<@NotNull @Size(max = 100) String> reservedUsernames,
    @Size(max = 2000) List<@NotNull @Size(max = 100) String> bannedWords) {

  public record Change(@NotBlank String key, @NotNull @Size(max = 2000) String value) {}
}
