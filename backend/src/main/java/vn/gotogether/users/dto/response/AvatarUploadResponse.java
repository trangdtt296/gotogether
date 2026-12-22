package vn.gotogether.users.dto.response;

/**
 * Ảnh đại diện vừa tải lên (A1 của APP-05). Ảnh chỉ gắn vào hồ sơ khi lưu hồ sơ với {@code
 * avatarAction = SET} và khóa này.
 */
public record AvatarUploadResponse(String avatarKey) {}
