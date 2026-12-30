package vn.gotogether.settings.dto.response;

import io.swagger.v3.oas.annotations.media.Schema;
import io.swagger.v3.oas.annotations.media.Schema.RequiredMode;
import java.util.List;
import vn.gotogether.settings.api.ParamValueType;

/** ADM-22: bảng tham số (giá trị, mặc định, khoảng cho phép) và 2 danh sách từ. */
public record SystemParametersResponse(
    @Schema(requiredMode = RequiredMode.REQUIRED) List<Parameter> parameters,
    @Schema(requiredMode = RequiredMode.REQUIRED) List<String> reservedUsernames,
    @Schema(requiredMode = RequiredMode.REQUIRED) List<String> bannedWords) {

  @Schema(name = "SystemParameterItem")
  public record Parameter(
      @Schema(requiredMode = RequiredMode.REQUIRED) String key,
      @Schema(requiredMode = RequiredMode.REQUIRED) String group,
      @Schema(requiredMode = RequiredMode.REQUIRED) String description,
      @Schema(requiredMode = RequiredMode.REQUIRED) ParamValueType type,
      @Schema(requiredMode = RequiredMode.REQUIRED) String value,
      @Schema(requiredMode = RequiredMode.REQUIRED) String defaultValue,
      Integer min,
      Integer max,
      @Schema(description = "Khóa tham số mà giá trị này không được vượt (BR-05, BR-08)")
          String limitKey,
      @Schema(description = "true: phải nhỏ hơn hẳn limitKey") Boolean limitStrict) {}
}
