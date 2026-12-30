package vn.gotogether.checkins.dto.response;

import java.time.Instant;

/**
 * Kết quả check-in hợp lệ: APP-18 đếm ngược tới {@code submitDeadlineAt} (BR-06).
 *
 * @param attemptId lượt làm nhiệm vụ vừa mở
 * @param checkinAt giờ máy chủ lúc check-in
 * @param submitDeadlineAt hạn gửi ảnh = min(2 phút, hạn chót tuần)
 * @param distanceM khoảng cách tới điểm nhiệm vụ (m); {@code null} với nhiệm vụ tự do
 * @param minFaces số khuôn mặt tối thiểu trong ảnh kép của lượt này (APP-18 BR-07)
 */
public record CheckinResponse(
    long attemptId, Instant checkinAt, Instant submitDeadlineAt, Integer distanceM, int minFaces) {}
