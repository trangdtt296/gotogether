package vn.gotogether.checkins.dto.request;

/**
 * Check-in nhiệm vụ (APP-17 AC-01). Máy chủ kiểm tra lại mọi điều kiện.
 *
 * @param groupId nhóm đang làm nhiệm vụ
 * @param latitude vĩ độ (WGS84)
 * @param longitude kinh độ (WGS84)
 * @param accuracyM sai số vị trí (m), V-02
 * @param mocked app phát hiện vị trí giả lập (chỉ Android), V-04
 */
public record CheckinRequest(
    Long groupId, Double latitude, Double longitude, Double accuracyM, Boolean mocked) {}
