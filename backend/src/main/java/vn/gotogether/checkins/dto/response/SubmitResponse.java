package vn.gotogether.checkins.dto.response;

import java.time.Instant;

/**
 * Kết quả gửi ảnh kép hợp lệ (APP-19): app mở APP-20.
 *
 * @param completionId lượt hoàn thành vừa ghi nhận
 * @param completedAt giờ máy chủ lúc bắt đầu nhận ảnh (BR-05)
 * @param points điểm nhóm nhận theo độ khó (BR-03)
 * @param memberCount số thành viên nhận tem, chụp lại lúc ghi nhận (BR-02)
 */
public record SubmitResponse(long completionId, Instant completedAt, int points, int memberCount) {}
