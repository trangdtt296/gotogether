package vn.gotogether.moderation.dto.request;

/**
 * Đặt lại tên nhóm vi phạm (ADM-17 A1).
 *
 * @param name tên mới theo quy tắc APP-12 (V-01)
 * @param reason 10–300 ký tự (V-02)
 */
public record RenameGroupByAdminRequest(String name, String reason) {}
