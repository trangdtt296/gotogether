package vn.gotogether.auth.dto.request;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotNull;

/** Thao tác chỉ cần thông tin thiết bị (đếm giới hạn gửi mã, nhật ký bảo mật). */
public record DeviceOnlyRequest(@NotNull @Valid LoginDeviceRequest device) {}
