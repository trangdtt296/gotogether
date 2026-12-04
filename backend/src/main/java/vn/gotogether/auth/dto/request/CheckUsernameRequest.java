package vn.gotogether.auth.dto.request;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

/**
 * Kiểm tra tên đăng nhập còn trống để báo sớm (APP-52 AC-02, BR-06).
 *
 * @param username tên người dùng nhập (app đã đổi chữ thường, loại ký tự không hợp lệ)
 * @param device thiết bị gọi, để áp giới hạn số lần kiểm tra mỗi phút (BR-06, V-08)
 */
public record CheckUsernameRequest(
    @NotNull @Size(max = 40) String username, @NotNull @Valid LoginDeviceRequest device) {}
