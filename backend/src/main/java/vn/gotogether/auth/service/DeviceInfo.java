package vn.gotogether.auth.service;

import vn.gotogether.auth.domain.DevicePlatform;

/** Thiết bị đăng nhập, lưu kèm phiên để hiển thị và tra soát. */
public record DeviceInfo(
    String deviceId, String deviceName, DevicePlatform platform, String ipAddress) {}
