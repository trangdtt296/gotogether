package vn.gotogether.users.dto.response;

/**
 * Kết quả hủy lịch phiên bản (ADM-26).
 *
 * @param versionLabel số phiên bản đã hủy, vd {@code 2.0}
 * @param draftId bản nháp giữ nội dung phiên bản đã hủy
 */
public record CancelLegalDocumentResponse(String versionLabel, long draftId) {}
